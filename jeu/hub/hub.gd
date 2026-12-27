extends Node3D
# Le hall de Boulomatic : prends une carte, glisse-la dans la pointeuse, tire le levier.
var clock: PunchClock
var boss: Robot
var arrow: HintArrow
var cards: Array[Spawner] = []
var _said := ""

func _ready() -> void:
	Room.make(self, Color("ffe3b8"), Color("5fb9b4"), Color("ef7d57"), Pal.TEAL)
	var sign_ := MeshKit.new().box(Vector3(2.0, 0.42, 0.08), Vector3(0, 2.3, -1.18), Pal.INK, 0.06)
	for i in 14:
		sign_.sphere(0.025, Vector3(-0.92 + i * 0.1415, 2.48, -1.13), Pal.YELLOW, Vector3.ONE, 8).sphere(0.025, Vector3(-0.92 + i * 0.1415, 2.12, -1.13), Pal.YELLOW, Vector3.ONE, 8)
	add_child(sign_.node(false))
	var t := Fonts.label("BOULOMATIC", 0.24, Pal.YELLOW, Fonts.TITLE)
	t.position = Vector3(0, 2.295, -1.13)
	add_child(t)
	_rack()
	clock = PunchClock.new()
	clock.setup(self, Vector3(0.88, 0.92, -0.78), -14)
	_options()
	for s in [["donut", 0.05], ["canard", 0.22], ["boulette", 0.36], ["boulette", 0.46], ["banane", 0.62], ["poulpe", 0.8]]:
		Spawner.make(self, s[0], Vector3(0.84, 0.92, s[1]), Vector3(0, -90, 0))
	arrow = HintArrow.new()
	arrow.delay = 4.0
	add_child(arrow)
	Sfx.play_music("hall")
	_welcome()

func _rack() -> void:
	add_child(MeshKit.new().box(Vector3(1.42, 0.62, 0.05), Vector3(-0.38, 1.13, -0.93), Pal.TEAL_D, 0.03, Vector3(-28, 0, 0)).node())
	var i := 0
	for id in Jobs.LIST:
		var col := i % 4
		var row := i / 4
		var p := Transform3D(Basis.from_euler(Vector3(deg_to_rad(-28), 0, 0)), Vector3(-0.38, 1.13, -0.93)) * Vector3((col - 1.5) * 0.33, 0.14 - row * 0.29, 0.035)
		var s := Spawner.make(self, "carte", p, Vector3(62, 0, 0), func(x): _print(x, id))
		s.name = id
		cards.append(s)
		i += 1

static func _print(x: Item, id: String) -> void:
	var j: Dictionary = Jobs.LIST[id]
	x.tags["metier"] = id
	x.model.scale = Vector3.ONE
	var face := Node3D.new()
	face.position.y = 0.0062
	face.rotation_degrees.x = -90
	x.model.add_child(face)
	face.add_child(MeshKit.new().box(Vector3(0.118, 0.085, 0.002), Vector3(0, -0.028, 0), j.couleur, 0.001).node(false))
	var l := Fonts.label(j.nom, 0.0225 if j.nom.length() < 8 else 0.018, Pal.INK, Fonts.TITLE)
	l.position = Vector3(0, 0.04, 0.002)
	face.add_child(l)
	var n := int(Game.done.get(id, 0))
	var s := Fonts.label("FAIT x%d" % n if n > 0 else "NOUVEAU", 0.02, Pal.WHITE, Fonts.TITLE)
	s.position = Vector3(0, -0.028, 0.003)
	face.add_child(s)

func _options() -> void:
	var l := Fonts.label("RÉGLAGES RIGOLOS", 0.042, Pal.INK, Fonts.TITLE)
	l.position = Vector3(-0.72, 0.925, 0.22)
	l.rotation_degrees = Vector3(-90, 90, 0)
	add_child(l)
	var i := 0
	for o in [["lune", "LUNE", Pal.PURPLE], ["geantes", "GROSSES MAINS", Pal.ORANGE], ["rebond", "REBOND", Pal.GREEN]]:
		var b := PushButton.make(self, Vector3(-0.97, 0.92, -0.02 + i * 0.22), o[2], "", 0.05, Vector3(0, 90, 0), true)
		b.on = Game.options[o[0]]
		b._mat.emission_enabled = b.on
		b._mat.emission = b._mat.albedo_color * 0.5
		b.pressed.connect(func(): Game.toggle(o[0]))
		var t := Fonts.label(o[1], 0.026, Pal.INK, Fonts.TEXT)
		t.position = Vector3(-0.85, 0.925, -0.02 + i * 0.22)
		t.rotation_degrees = Vector3(-90, 90, 0)
		add_child(t)
		i += 1
	var h := PushButton.make(self, Vector3(-0.97, 0.92, 0.72), Pal.BLUE, "", 0.05, Vector3(0, 90, 0))
	h.pressed.connect(func(): Game.player.calibrate())
	var t2 := Fonts.label("MA TAILLE", 0.026, Pal.INK, Fonts.TEXT)
	t2.position = Vector3(-0.85, 0.925, 0.72)
	t2.rotation_degrees = Vector3(-90, 90, 0)
	add_child(t2)

func _welcome() -> void:
	boss = Robot.make(self, Cast.PATRON)
	await boss.enter(0.62)
	boss.say("Bienvenue chez Boulomatic, humain ! Prends une carte de métier.")
	arrow.point("carte")

func _process(_dt: float) -> void:
	if boss == null or not is_instance_valid(boss) or boss.walking != 0.0:
		return
	var id := ""
	for h in Hand.both:
		if is_instance_valid(h.held) and h.held is Item and h.held.kind == "carte":
			id = h.held.tags.metier
	if is_instance_valid(clock.slot.item):
		id = "!"
	if id == _said or id == "":
		return
	_said = id
	if id == "!":
		boss.say("Parfait ! Tire le levier rouge pour pointer !")
		arrow.point(clock.lever)
	else:
		boss.say(Jobs.LIST[id].blabla)
		arrow.point(clock.slot)
