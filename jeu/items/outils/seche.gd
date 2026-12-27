extends ItemDef
# Sèche-cheveux

func _init() -> void:
	title = "Sèche-cheveux"
	box(0.07, 0.15, 0.18)
	tool = "res://tools/dryer.gd"
	mass = 0.3
	grip = MeshKit.at(Vector3(-0.03, 0.03, -0.03))

func build(m: MeshKit) -> void:
	m.cyl(0.034, 0.12, Vector3(0, 0.04, -0.01), Pal.PINK, 0.01, Vector3(90, 0, 0))
	m.cyl(0.025, 0.05, Vector3(0, 0.04, -0.075), Pal.INK, 0.004, Vector3(90, 0, 0))
	m.box(Vector3(0.03, 0.1, 0.036), Vector3(0, -0.03, 0.01), Pal.PINK.darkened(0.12), 0.012, Vector3(8, 0, 0))
