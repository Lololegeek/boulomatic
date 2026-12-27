class_name Job
extends Node3D
# Base d'un métier. Un métier = build() pour le décor + play() pour l'histoire, écrite comme une liste de choses à faire.

signal tick
signal goal_started(id: String)
const TOP := 0.92
const REFUSE := ["Euh... c'est pas ça, humain.", "Non merci, j'ai déjà mangé un boulon.", "Relis le panneau !", "Intéressant. Mais non.", "Mon grand-père le toaster aurait fait mieux."]
var id := ""
var total := 1
var step := 0
var goal_id := ""
var board: Board
var arrow: HintArrow
var zone: Zone
var robot: Robot
var cord: Cord
var eaten := {}
var overtime := false
var _t := 0.0
var _clean := 0.0

func _ready() -> void:
	board = Board.new()
	add_child(board)
	arrow = HintArrow.new()
	add_child(arrow)
	cord = Cord.make(self, Vector3(0.62, 1.52, -0.42), "SORTIE")
	cord.pulled.connect(func(): Game.go_hub())
	Sfx.play_music(music())
	build()
	_run()

func music() -> String:
	return "boulot"

func build() -> void:
	pass

func play() -> void:
	pass

# Heures sup : commandes au hasard, sans fin.
func order() -> void:
	await pause(5)

func _run() -> void:
	await pause(1.2)
	board.head(Jobs.LIST[id].nom)
	await play()
	Game.complete(id)
	Sfx.play("bravo", Vector3(0, 1.5, -1))
	for i in 3:
		Confetti.burst(self, Vector3(i - 1, 1.9, -1.0), 60)
	board.show_goal("Journée terminée !", "Tu peux tirer sur SORTIE, ou rester faire des heures sup (payées en applaudissements).")
	await pause(7)
	overtime = true
	while true:
		await order()
		await pause(1)

func _process(dt: float) -> void:
	_t += dt
	_clean += dt
	if _t > 0.1:
		_t = 0.0
		tick.emit()
	if _clean > 1.5:
		_clean = 0.0
		Items.tidy()

func pause(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		await tick
		left -= 0.1

func on_eat(it: Item) -> void:
	eaten[it.kind] = int(eaten.get(it.kind, 0)) + 1

# --- Emplacements : F devant, L à gauche, R à droite ---
func F(x: float, z := 0.0) -> Vector3:
	return Vector3(x, TOP, -0.78 + z)

func L(z: float, x := 0.0) -> Vector3:
	return Vector3(-0.98 + x, TOP, z)

func R(z: float, x := 0.0) -> Vector3:
	return Vector3(0.98 + x, TOP, z)

func stock(list: Array) -> void:
	for s in list:
		Spawner.make(self, s[0], s[1], Vector3(0, s[2] if s.size() > 2 else 0, 0))

func delivery(pos: Vector3, text := "ICI") -> void:
	zone = Zone.make(self, pos + Vector3.UP * 0.14, Vector3(0.36, 0.32, 0.34))
	add_child(MeshKit.new().box(Vector3(0.32, 0.008, 0.3), pos + Vector3.UP * 0.004, Pal.YELLOW, 0.003).box(Vector3(0.28, 0.0085, 0.26), pos + Vector3.UP * 0.0045, Pal.CREAM, 0.003).node(false))
	var l := Fonts.label(text, 0.06, Pal.ORANGE, Fonts.TITLE)
	l.position = pos + Vector3(0, 0.0105, 0.07)
	l.rotation_degrees.x = -90
	add_child(l)

# --- Personnages ---
func client(look: Dictionary, line: String, x := 0.0, z := -1.62) -> Robot:
	robot = Robot.make(self, look)
	await robot.enter(x, z)
	robot.say(line)
	await pause(1.0)
	return robot

func bye(line: String) -> void:
	robot.say(line)
	robot.happy()
	await pause(2.2)
	robot.leave()
	robot = null
	await pause(0.7)

# --- Objectifs ---
func goal(gid: String, text: String, cond: Callable, hint: Variant = null) -> void:
	goal_id = gid
	step += 1
	board.show_goal("Heures sup" if overtime else "%d / %d" % [mini(step, total), total], text)
	arrow.point(hint)
	goal_started.emit(gid)
	while not cond.call():
		await tick
	arrow.point(null)
	goal_id = ""
	Sfx.play("super", Vector3(0, 1.4, -0.8))
	board.check()

# Attend qu'un objet qui convient soit posé sur le tapis, puis le donne au client.
func want(gid: String, text: String, ok: Callable, hint: Variant = null) -> Item:
	var found := [null]
	await goal(gid, text, func(): return _look_for(ok, found), hint)
	if robot and is_instance_valid(found[0]):
		await robot.take(found[0])
	return found[0]

func _look_for(ok: Callable, found: Array) -> bool:
	for x in zone.items():
		if x.pin_owner or x.tags.has("fixe") or x.linear_velocity.length() > 0.5:
			continue
		if ok.call(x) or x.contents.any(ok):
			found[0] = x
			return true
		x.tags["attente"] = x.tags.get("attente", 0.0) + 0.1
		if x.tags["attente"] > 3.5 and x.tags["attente"] < 3.65 and robot:
			robot.say(REFUSE.pick_random())
	return false

# L'objet lui-même, ou un de ceux posés dessus / dedans, remplit la condition.
static func holds(x: Item, ok: Callable) -> bool:
	return ok.call(x) or x.contents.any(ok)

static func how_many(x: Item, kind: String) -> int:
	return x.contents.filter(func(c): return c.kind == kind).size()
