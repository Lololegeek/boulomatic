extends ItemDef
# Gâteau

func _init() -> void:
	title = "Gâteau"
	food = true
	cyl(0.085, 0.075)
	stack = "ring"
	mass = 0.4
	sound = "flap"

func build(m: MeshKit) -> void:
	m.cyl(0.085, 0.06, Vector3(0, -0.007, 0), Pal.PINK, 0.012)
	m.cyl(0.088, 0.02, Vector3(0, 0.028, 0), Pal.WHITE, 0.008)
	for i in 8:
		m.sphere(0.013, Vector3(cos(i * PI / 4) * 0.074, 0.036, sin(i * PI / 4) * 0.074), Pal.RED, Vector3.ONE, 8)
