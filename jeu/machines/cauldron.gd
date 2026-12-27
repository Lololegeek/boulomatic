class_name Cauldron
extends Machine
# Marmite : on jette dedans, on touille avec le bouton, il en sort quelque chose.
signal mixed(what: Array)
var output := "soupe"
var inside: Array[String] = []
var color := Color("9ad6e8")
var zone: Zone
var liquid: MeshInstance3D
var liquid_mat: StandardMaterial3D
var button: PushButton
var screen: Label3D
var spot := Vector3(0.24, 0.0, 0.05)
const TONES := {"tomate": Pal.RED, "tomate_t": Pal.RED, "carotte": Pal.ORANGE, "champignon": Color("b98a6a"), "salade": Pal.GREEN, "piment": Color("ff2a10"), "fromage": Pal.YELLOW, "fiole_rouge": Pal.RED, "fiole_bleue": Pal.BLUE, "fiole_jaune": Pal.YELLOW, "ver": Pal.PINK, "oeil": Pal.WHITE, "cerveau": Pal.PINK, "patate": Color("e8cf8a")}

static func make(parent: Node3D, pos: Vector3, out: String, skin := Pal.STEEL, turn := 0.0) -> Cauldron:
	var c := Cauldron.new()
	c.output = out
	c.set_meta("skin", skin)
	c.setup(parent, pos, turn)
	return c

func _ready() -> void:
	var skin: Color = get_meta("skin")
	var m := MeshKit.new()
	m.lathe([Vector2(0, 0.02), Vector2(0.1, 0.02), Vector2(0.15, 0.08), Vector2(0.155, 0.17), Vector2(0.145, 0.21), Vector2(0.16, 0.225), Vector2(0.15, 0.235), Vector2(0.132, 0.215), Vector2(0.135, 0.15)], Vector3.ZERO, skin, 24, Vector3.ZERO, true)
	for i in 3:
		m.sphere(0.022, Vector3(cos(i * 2.09) * 0.1, 0.015, sin(i * 2.09) * 0.1), skin.darkened(0.3))
	for s in [-1, 1]:
		m.torus(0.03, 0.009, Vector3(s * 0.17, 0.17, 0), skin.darkened(0.3), Vector3(90, 0, 0), 12)
	add_child(m.node())
	for i in 8:
		var a := i * PI / 4
		solid(Vector3(0.03, 0.2, 0.12), Vector3(cos(a) * 0.15, 0.12, sin(a) * 0.15))
	liquid = MeshKit.new().cyl(0.135, 0.01, Vector3.ZERO, Pal.WHITE, 0.0).node(false)
	liquid.position.y = 0.16
	liquid_mat = MeshKit.mat().duplicate()
	liquid_mat.albedo_color = color
	liquid.material_override = liquid_mat
	add_child(liquid)
	zone = Zone.make(self, Vector3(0, 0.13, 0), Vector3(0.26, 0.17, 0.26))
	button = PushButton.make(self, Vector3(0.0, 0.0, 0.235), Pal.GREEN, "TOUILLE", 0.042)
	button.pressed.connect(mix)
	screen = title("vide", Vector3(0, 0.31, -0.1), 0.035, Pal.INK)

func _physics_process(_dt: float) -> void:
	liquid.position.y = 0.16 + sin(Time.get_ticks_msec() * 0.003) * 0.004
	for x in zone.items():
		if inside.size() >= 6:
			x.linear_velocity = Vector3(0.6, 2.4, 0.4)
			continue
		inside.append(x.kind)
		color = color.lerp(TONES.get(x.kind, Pal.PURPLE), 0.6 if inside.size() == 1 else 0.42)
		liquid_mat.albedo_color = color
		Sfx.play("plouf", global_position)
		Puff.make(self, global_position + Vector3.UP * 0.2, color, 8, 0.05, 0.7)
		x.queue_free()
		screen.text = "%d ingrédient%s" % [inside.size(), "s" if inside.size() > 1 else ""]

func mix() -> void:
	if inside.is_empty():
		screen.text = "Mets un truc dedans !"
		return
	Sfx.play("glouglou", global_position)
	Puff.make(self, global_position + Vector3.UP * 0.25, color, 18, 0.08, 0.9)
	var it := Items.spawn(output, to_global(spot + Vector3.UP * 0.12))
	it.tags["recette"] = inside.duplicate()
	for k in inside:
		it.tags[k] = true
	it.recolor(Pal.WHITE.lerp(color, 0.75))
	mixed.emit(inside.duplicate())
	inside.clear()
	color = Color("9ad6e8")
	liquid_mat.albedo_color = color
	screen.text = "vide"
