extends ItemDef
# Peinture dorée

func _init() -> void:
	title = "Peinture dorée"
	cyl(0.03, 0.17)
	tool = "res://tools/spray.gd"
	mass = 0.2
	sound = "canette"
	extra = {"couleur": Color("ffc21a")}
	grip = MeshKit.at(Vector3(-0.035, -0.02, -0.035))

func build(m: MeshKit) -> void:
	m.cyl(0.03, 0.125, Vector3(0, -0.02, 0), Color("ffc21a"), 0.008)
	m.cyl(0.0305, 0.03, Vector3(0, -0.03, 0), Pal.WHITE, 0.0)
	m.cyl(0.022, 0.022, Vector3(0, 0.05, 0), Pal.GREY, 0.006)
	m.cyl(0.011, 0.024, Vector3(0, 0.072, 0), Pal.WHITE, 0.003)
	m.box(Vector3(0.006, 0.006, 0.008), Vector3(0, 0.075, -0.012), Pal.INK, 0.001)
