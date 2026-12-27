extends ItemDef
# Canard en plastique

func _init() -> void:
	title = "Canard en plastique"
	box(0.09, 0.085, 0.1)
	price = 4.0
	mass = 0.08
	sound = "coin"

func build(m: MeshKit) -> void:
	m.sphere(0.042, Vector3(0, -0.012, 0.01), Pal.YELLOW, Vector3(1, 0.75, 1.2))
	m.sphere(0.028, Vector3(0, 0.03, -0.022), Pal.YELLOW)
	m.box(Vector3(0.024, 0.008, 0.024), Vector3(0, 0.026, -0.052), Pal.ORANGE, 0.004)
	for s in [-1, 1]:
		m.sphere(0.005, Vector3(s * 0.014, 0.038, -0.044), Pal.INK, Vector3.ONE, 7)
		m.sphere(0.022, Vector3(s * 0.038, -0.008, 0.016), Pal.YELLOW.darkened(0.08), Vector3(0.4, 0.7, 1.2), 10)
