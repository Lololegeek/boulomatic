class_name DrinkMachine
extends Machine
# Distributeur : pose un verre, choisis un bouton. Sert pour le café et la granita.
var cup_kind := "tasse"
var flavors := {}
var zone: Zone
var pour := 0.0
var flavor := ""
var stream: MeshInstance3D

static func make(parent: Node3D, pos: Vector3, name_: String, cup: String, flavors_: Dictionary, skin: Color, turn := 0.0) -> DrinkMachine:
	var d := DrinkMachine.new()
	d.cup_kind = cup
	d.flavors = flavors_
	d.set_meta("skin", skin)
	d.set_meta("nom", name_)
	d.setup(parent, pos, turn)
	return d

func _ready() -> void:
	var skin: Color = get_meta("skin")
	var m := MeshKit.new()
	m.box(Vector3(0.3, 0.42, 0.14), Vector3(0, 0.21, -0.1), skin, 0.03)
	m.box(Vector3(0.3, 0.13, 0.26), Vector3(0, 0.355, -0.03), skin, 0.03)
	m.box(Vector3(0.28, 0.025, 0.22), Vector3(0, 0.0125, 0.03), Pal.STEEL, 0.008)
	m.cyl(0.02, 0.04, Vector3(0, 0.28, 0.04), Pal.INK, 0.004)
	add_child(m.node())
	title(get_meta("nom"), Vector3(0, 0.39, 0.104), 0.036)
	solid(Vector3(0.3, 0.42, 0.14), Vector3(0, 0.21, -0.1))
	solid(Vector3(0.28, 0.025, 0.22), Vector3(0, 0.0125, 0.03))
	zone = Zone.make(self, Vector3(0, 0.1, 0.04), Vector3(0.18, 0.2, 0.18))
	var i := 0
	for f in flavors:
		var b := PushButton.make(self, Vector3((i - (flavors.size() - 1) / 2.0) * 0.09, 0.325, 0.098), flavors[f], "", 0.026, Vector3(90, 0, 0))
		b.name = f
		b.pressed.connect(func(): flavor = f; pour = 1.3; Sfx.play("glouglou", global_position))
		i += 1
	stream = MeshKit.new().cyl(0.008, 0.24, Vector3(0, 0.15, 0.04), Pal.WHITE, 0.0).node(false)
	stream.material_override = MeshKit.mat().duplicate()
	stream.visible = false
	add_child(stream)

func button(f: String) -> PushButton:
	return get_node(NodePath(f))

func _physics_process(dt: float) -> void:
	stream.visible = pour > 0.0
	if pour <= 0.0:
		return
	pour -= dt
	stream.material_override.albedo_color = flavors[flavor]
	for x in zone.items(true):
		if x.kind == cup_kind and not x.tags.has("plein") and pour < 0.4:
			x.tags["plein"] = flavor
			x.tags[flavor] = true
			var h := x.def.size.y / 2
			var top := MeshKit.new().cyl(x.def.size.x * 0.42, 0.01, Vector3(0, h - 0.014, 0), flavors[flavor], 0.0)
			if cup_kind == "gobelet":
				top.sphere(0.034, Vector3(0, h, 0), flavors[flavor], Vector3(1, 0.8, 1))
				top.cyl(0.004, 0.1, Vector3(0.015, h + 0.04, 0), Pal.RED, 0.001, Vector3(0, 0, -14))
			x.model.add_child(top.node(false))
			Sfx.play("ding", x.global_position, 0.7)
