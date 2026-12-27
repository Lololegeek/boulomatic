extends ItemDef
# Roue crevée

func _init() -> void:
	title = "Roue crevée"
	box(0.3, 0.24, 0.09)
	mass = 0.6
	sound = "pneu"

func build(m: MeshKit) -> void:
	m.xf = Transform3D(Basis.from_scale(Vector3(1.05, 0.8, 1.15)), Vector3.ZERO)
	m.torus(0.105, 0.045, Vector3.ZERO, Pal.INK, Vector3(90, 0, 0), 20)
	m.cyl(0.075, 0.06, Vector3.ZERO, Pal.BROWN, 0.012, Vector3(90, 0, 0))
	for i in 5:
		m.cyl(0.012, 0.072, Vector3(cos(i * 1.257) * 0.04, sin(i * 1.257) * 0.04, 0), Pal.BROWN.darkened(0.35), 0.003, Vector3(90, 0, 0), -1, 8)
