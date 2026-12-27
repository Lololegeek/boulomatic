extends ItemDef
# Donut

func _init() -> void:
	title = "Donut"
	food = true
	cyl(0.05, 0.034)
	mass = 0.09
	sound = "flap"

func build(m: MeshKit) -> void:
	m.torus(0.033, 0.018, Vector3(0, -0.002, 0), Pal.BREAD)
	m.torus(0.033, 0.0172, Vector3(0, 0.004, 0), Pal.PINK)
	for i in 10:
		m.box(Vector3(0.008, 0.003, 0.003), Vector3(cos(i * 0.63) * (0.026 + 0.012 * (i % 2)), 0.021, sin(i * 0.63) * (0.026 + 0.012 * (i % 2))), [Pal.YELLOW, Pal.TEAL, Pal.WHITE][i % 3], 0.001, Vector3(0, i * 50, 0))
