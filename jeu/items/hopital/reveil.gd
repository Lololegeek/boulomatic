extends ItemDef
# Réveil

func _init() -> void:
	title = "Réveil"
	box(0.1, 0.11, 0.06)
	mass = 0.2
	sound = "metal"
	price = 5.0

func build(m: MeshKit) -> void:
	m.cyl(0.045, 0.045, Vector3(0, -0.005, 0), Pal.BLUE, 0.01, Vector3(90, 0, 0))
	m.cyl(0.036, 0.048, Vector3(0, -0.005, 0), Pal.WHITE, 0.002, Vector3(90, 0, 0))
	m.box(Vector3(0.005, 0.024, 0.004), Vector3(0, 0.006, 0.025), Pal.INK, 0.001)
	m.box(Vector3(0.018, 0.005, 0.004), Vector3(0.008, -0.005, 0.025), Pal.RED, 0.001)
	for s in [-1, 1]:
		m.sphere(0.018, Vector3(s * 0.028, 0.042, 0), Pal.YELLOW, Vector3(1, 0.7, 1), 10)
