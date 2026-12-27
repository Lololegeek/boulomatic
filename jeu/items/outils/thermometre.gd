extends ItemDef
# Thermomètre

func _init() -> void:
	title = "Thermomètre"
	box(0.03, 0.03, 0.2)
	mass = 0.06
	grip = MeshKit.at(Vector3(-0.03, 0, -0.06), Vector3(0, 0, 0))

func build(m: MeshKit) -> void:
	m.capsule(0.013, 0.19, Vector3.ZERO, Pal.WHITE, Vector3(90, 0, 0))
	m.sphere(0.015, Vector3(0, 0, -0.085), Pal.RED)
	m.box(Vector3(0.006, 0.006, 0.12), Vector3(0, 0.011, -0.01), Pal.RED, 0.002)
