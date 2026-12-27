extends RefCounted
var bot: Bot
var job: Job

func mat(x := 0.0, z := 0.0, y := 0.07) -> Vector3:
	return job.F(0.24 + x, z) + Vector3.UP * y

func scanner() -> void:
	for x in Item.all.filter(func(x): return x.pin_owner == null and x.def.price > 0 and x.kind != "gobelet"):
		await bot.grab(x)
		await bot.put(job.scanner.to_global(Vector3(0, 0.16, 0.02)), false)
		await bot.put(job.F(-0.12 + randf_range(-0.05, 0.05), 0.14) + Vector3.UP * 0.12)

func sac() -> void:
	for k in ["chips"]:
		pass
	await bot.carry("sac", mat(0, -0.02, 0.1))
	for x in ["soda", "canard", "papier_wc"]:
		await bot.carry(x, mat(0, -0.02, 0.26))

func monnaie() -> void:
	await bot.carry("billet", mat(-0.05, 0, 0.05))
	for i in 2:
		await bot.carry("piece", mat(0.06, i * 0.06 - 0.03, 0.05))

func hotdog() -> void:
	await bot.carry("painhd", mat(0, 0, 0.05))
	await bot.carry("saucisse", mat(0, 0, 0.12))
	for k in ["ketchup", "moutarde"]:
		await bot.grab(k)
		await bot.put(mat(0.0, 0.06, 0.24), false)
		bot.use_v = 1.0
		await bot.wait(0.4)
		bot.use_v = 0.0
		await bot.put(job.R(0.2, -0.2 if k == "ketchup" else -0.08) + Vector3.UP * 0.12)

func granita() -> void:
	await bot.carry("gobelet", job.slush.to_global(Vector3(0, 0.1, 0.04)))
	await bot.poke(job.slush.button("bleu"))
	await bot.wait(1.6)
	await bot.carry(Item.all.filter(func(x): return x.kind == "gobelet" and x.tags.has("bleu"))[0], mat())

func voleur() -> void:
	for i in 3:
		await bot.grab("canard")
		await bot.throw_at(job.robot.global_position + Vector3.UP * 1.2)

func donut() -> void:
	await bot.carry("donut", mat())
