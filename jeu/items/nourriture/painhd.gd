extends ItemDef
# Pain à hot-dog

func _init() -> void:
	title = "Pain à hot-dog"
	food = true
	box(0.17, 0.05, 0.075)
	stack = "in"
	mass = 0.1
	sound = "flap"

func build(m: MeshKit) -> void:
	m.capsule(0.024, 0.17, Vector3(0, -0.004, 0.02), Pal.BREAD, Vector3(0, 0, 90))
	m.capsule(0.024, 0.17, Vector3(0, -0.004, -0.02), Pal.BREAD, Vector3(0, 0, 90))
	m.box(Vector3(0.14, 0.02, 0.05), Vector3(0, -0.012, 0), Pal.BREAD.lightened(0.3), 0.008)
