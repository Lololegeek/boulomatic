extends ItemDef
# Tondeuse

func _init() -> void:
	title = "Tondeuse"
	box(0.05, 0.05, 0.19)
	tool = "res://tools/clipper.gd"
	mass = 0.25
	grip = MeshKit.at(Vector3(-0.03, 0, -0.04), Vector3(15, 0, 0))

func build(m: MeshKit) -> void:
	m.box(Vector3(0.045, 0.045, 0.14), Vector3(0, 0, 0.02), Pal.PURPLE, 0.018)
	m.box(Vector3(0.052, 0.02, 0.03), Vector3(0, 0.0, -0.062), Pal.GREY, 0.005)
	for i in 6:
		m.box(Vector3(0.004, 0.014, 0.018), Vector3((i - 2.5) * 0.009, 0, -0.082), Pal.WHITE, 0.001)
