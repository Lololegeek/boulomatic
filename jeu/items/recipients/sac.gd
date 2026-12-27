extends ItemDef
# Sac

func _init() -> void:
	title = "Sac"
	box(0.18, 0.18, 0.13)
	stack = "in"
	mass = 0.08
	sound = "papier"

func build(m: MeshKit) -> void:
	for s in [-1, 1]:
		m.box(Vector3(0.18, 0.18, 0.006), Vector3(0, 0, s * 0.062), Color("cf9a62"), 0.002)
		m.box(Vector3(0.006, 0.18, 0.13), Vector3(s * 0.087, 0, 0), Color("c28d55"), 0.002)
	m.box(Vector3(0.18, 0.006, 0.13), Vector3(0, -0.087, 0), Color("b8834c"), 0.002)
	m.cyl(0.04, 0.004, Vector3(0, 0, 0.066), Pal.TEAL, 0.001, Vector3(90, 0, 0))
