extends ItemDef
# Roue bling-bling

func _init() -> void:
	title = "Roue bling-bling"
	box(0.3, 0.3, 0.09)
	mass = 0.6
	sound = "pneu"

func build(m: MeshKit) -> void:
	m.torus(0.105, 0.045, Vector3.ZERO, Pal.WHITE, Vector3(90, 0, 0), 20)
	m.cyl(0.075, 0.06, Vector3.ZERO, Color("ffc21a"), 0.012, Vector3(90, 0, 0))
	for i in 5:
		m.cyl(0.012, 0.072, Vector3(cos(i * 1.257) * 0.04, sin(i * 1.257) * 0.04, 0), Color("ffc21a").darkened(0.35), 0.003, Vector3(90, 0, 0), -1, 8)
