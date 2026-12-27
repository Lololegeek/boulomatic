class_name Stove
extends Machine
# Plaque deux feux : tout ce qui est dessus cuit. Les œufs s'y cassent tout seuls.
var burners: Array[PushButton] = []
var zones: Array[Zone] = []
var glow: Array[MeshInstance3D] = []
var fry: AudioStreamPlayer3D
var smoke := 0.0

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.56, 0.05, 0.42), Vector3(0, 0.025, 0), Pal.STEEL, 0.015)
	for s in [-1, 1]:
		m.cyl(0.115, 0.012, Vector3(s * 0.135, 0.054, -0.045), Pal.INK, 0.004)
		m.lathe([Vector2(0.1, 0.058), Vector2(0.112, 0.085), Vector2(0.106, 0.085), Vector2(0.095, 0.064), Vector2(0, 0.064)], Vector3(s * 0.135, 0, -0.045), Pal.DARK, 20)
		m.capsule(0.013, 0.15, Vector3(s * 0.29, 0.082, -0.045), Pal.INK, Vector3(0, 0, 90))
	add_child(m.node())
	solid(Vector3(0.56, 0.05, 0.42), Vector3(0, 0.025, 0))
	for s in [-1, 1]:
		solid(Vector3(0.2, 0.014, 0.2), Vector3(s * 0.135, 0.057, -0.045))
		var g := MeshKit.new().torus(0.085, 0.006, Vector3(s * 0.135, 0.066, -0.045), Pal.ORANGE).node(false)
		g.visible = false
		add_child(g)
		glow.append(g)
		zones.append(Zone.make(self, Vector3(s * 0.135, 0.12, -0.045), Vector3(0.24, 0.16, 0.24)))
		var b := PushButton.make(self, Vector3(s * 0.135, 0.05, 0.155), Pal.RED, "FEU", 0.032, Vector3.ZERO, true)
		burners.append(b)
	fry = Sfx.loop("friture", self)

func _physics_process(dt: float) -> void:
	var cooking := false
	smoke -= dt
	for i in 2:
		glow[i].visible = burners[i].on
		for x in zones[i].items():
			if x.kind == "oeuf" and x.pin_owner == null:
				Sfx.play("croc", x.global_position, 0.8, 1.6)
				x = Items.swap(x, "oeuf_plat")
			if burners[i].on:
				for y: Item in [x] + x.contents:
					if y.def.cook:
						cooking = true
						y.add_heat(dt / 5.0 if y.heat < 1.0 else dt / 11.0)
						if smoke < 0.0:
							smoke = 0.35
							Puff.make(self, y.global_position, Pal.DARK if y.burnt() else Pal.WHITE, 2, 0.04, 0.35)
	if cooking != fry.playing:
		fry.playing = cooking
