extends ItemDef
# Couteau

func _init() -> void:
	title = "Couteau"
	box(0.034, 0.05, 0.27)
	tool = "res://tools/knife.gd"
	mass = 0.2
	sound = "metal"
	grip = MeshKit.at(Vector3(-0.03, 0, -0.03), Vector3(35, 0, 0))

func build(m: MeshKit) -> void:
	m.box(Vector3(0.022, 0.032, 0.11), Vector3(0, 0, 0.07), Pal.RED, 0.01)
	m.box(Vector3(0.006, 0.046, 0.15), Vector3(0, -0.004, -0.06), Color("dfe5ee"), 0.0028)
