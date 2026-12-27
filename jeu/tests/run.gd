extends Node3D
# Joue un métier du début à la fin avec une main virtuelle. Arguments : job=cuistot shots=/tmp/x
var bot: Bot
var args := {}
var solved := 0
var failed := false

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var p := a.split("=")
		args[p[0]] = p[1] if p.size() > 1 else "1"
	RenderingServer.render_loop_enabled = false
	add_child(load("res://main.gd").new())
	bot = Bot.new()
	add_child(bot)
	await _wait(2.0)
	if args.has("shots") and args.get("job", "hall") == "hall":
		await _hub()
		return
	var id: String = args.get("job", "cuistot")
	if args.has("carte"):
		await bot.grab(Item.all.filter(func(x): return x.kind == "carte" and x.tags.get("metier") == id)[0])
		await bot.put(Game.place.clock.slot.global_position)
		await bot.pull(Game.place.clock.lever)
	else:
		Game.go_job(id)
	await _wait(1.0)
	var job: Job = Game.place
	_worker(job)
	var t := 0.0
	while not job.overtime and t < 420.0 and not failed:
		await _wait(0.5)
		t += 0.5
	print("RESULTAT %s : %d objectifs résolus sur %d, %s en %d s de jeu" % [id, solved, job.total, "FINI" if job.overtime else "BLOQUÉ sur " + job.goal_id, t])
	if args.has("sortie"):
		await bot.tug(job.cord)
		await _wait(2.0)
		print("SORTIE : ", Game.place.get_script().resource_path)
	get_tree().quit(0 if job.overtime else 1)

func _wait(s: float) -> void:
	var left := s
	while left > 0.0:
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()

func shot(name_: String) -> void:
	if not args.has("shots"):
		return
	# Rendu coupé entre deux photos (bien plus rapide) : demande --fixed-fps.
	RenderingServer.render_loop_enabled = true
	Game.player.camera.fov = 88
	if not args.has("libre"):
		Game.player.camera.rotation_degrees = Vector3(-17, 0, 0)
	for i in 6:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [args.shots, name_], 0.9)
	print("  rendu ", name_, " : ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " appels, ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " triangles")
	RenderingServer.render_loop_enabled = false

func _hub() -> void:
	await _wait(3.0)
	await shot("hall")
	args["libre"] = "1"
	for a in [["gauche", 62.0], ["droite", -62.0]]:
		Game.player.camera.rotation_degrees = Vector3(-30, a[1], 0)
		await shot("hall_" + a[0])
	get_tree().quit()

# Un seul solveur à la fois, sinon deux cerveaux se battent pour la même main.
func _worker(job: Job) -> void:
	var last := -1
	while is_instance_valid(job) and not job.overtime and not failed:
		if job.goal_id != "" and job.step != last:
			last = job.step
			await _solve(job.goal_id, job)
		else:
			await _wait(0.1)

func _solve(id: String, job: Job) -> void:
	await _wait(0.6)
	await shot("%s_%02d_%s" % [job.id, job.step, id])
	var s: Object = load("res://tests/solve_%s.gd" % job.id).new()
	if not s.has_method(id):
		print("  pas de solution pour ", id)
		failed = true
		return
	s.set("bot", bot)
	s.set("job", job)
	var step := job.step
	for attempt in 4:
		await s.call(id)
		bot.drop()
		var t := 0.0
		while job.step == step and job.goal_id == id and t < 4.0:
			await _wait(0.25)
			t += 0.25
		if job.goal_id != id or job.step != step:
			solved += 1
			print("  ok %s%s" % [id, "" if attempt == 0 else " (essai %d)" % (attempt + 1)])
			return
	print("  ECHEC ", id, " | tapis : ", job.zone.items().map(func(x): return [x.kind, x.heat, x.contents.map(func(c): return c.kind), x.tags.keys()]) if job.zone else "")
	await shot("%s_echec" % job.id)
	failed = true
