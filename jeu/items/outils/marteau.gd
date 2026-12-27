extends ItemDef
# Marteau à réflexes

func _init() -> void:
	title = "Marteau à réflexes"
	box(0.1, 0.05, 0.25)
	tool = "res://tools/hammer.gd"
	mass = 0.25
	grip = MeshKit.at(Vector3(-0.03, 0, -0.03), Vector3(35, 0, 0))

func build(m: MeshKit) -> void:
	m.cyl(0.01, 0.2, Vector3(0, 0, 0.02), Pal.WOOD, 0.003, Vector3(90, 0, 0))
	m.capsule(0.026, 0.1, Vector3(0, 0, -0.095), Pal.ORANGE, Vector3(0, 0, 90))
