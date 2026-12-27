extends ItemDef
# Flamant rose

func _init() -> void:
	title = "Flamant rose"
	box(0.06, 0.2, 0.13)
	mass = 0.1

func build(m: MeshKit) -> void:
	m.cyl(0.004, 0.11, Vector3(0, -0.045, 0), Pal.INK, 0.001)
	m.sphere(0.034, Vector3(0, 0.02, 0.01), Color("ff6fb0"), Vector3(0.8, 0.8, 1.3))
	m.capsule(0.009, 0.08, Vector3(0, 0.055, -0.03), Color("ff6fb0"), Vector3(-15, 0, 0), 8)
	m.sphere(0.015, Vector3(0, 0.095, -0.045), Color("ff6fb0"))
	m.cyl(0.007, 0.024, Vector3(0, 0.09, -0.064), Pal.INK, 0.001, Vector3(-110, 0, 0), 0.001, 8)
