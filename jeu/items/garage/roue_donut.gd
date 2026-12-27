extends ItemDef
# Roue donut

func _init() -> void:
	title = "Roue donut"
	box(0.3, 0.3, 0.09)
	mass = 0.4
	sound = "pneu"
	food = true

func build(m: MeshKit) -> void:
	m.torus(0.098, 0.05, Vector3.ZERO, Pal.BREAD, Vector3(90, 0, 0), 20)
	m.torus(0.098, 0.049, Vector3(0, 0, 0.008), Pal.PINK, Vector3(90, 0, 0), 20)
	for i in 14:
		m.box(Vector3(0.024, 0.008, 0.008), Vector3(cos(i * 0.45) * (0.08 + 0.035 * (i % 2)), sin(i * 0.45) * (0.08 + 0.035 * (i % 2)), 0.055), [Pal.YELLOW, Pal.TEAL, Pal.WHITE][i % 3], 0.003, Vector3(0, 0, i * 50))
