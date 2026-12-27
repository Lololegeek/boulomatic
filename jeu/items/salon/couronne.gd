extends ItemDef
# Couronne

func _init() -> void:
	title = "Couronne"
	cyl(0.09, 0.08)
	mass = 0.15
	sound = "metal"

func build(m: MeshKit) -> void:
	m.lathe([Vector2(0.086, -0.04), Vector2(0.09, 0.005), Vector2(0.082, 0.005), Vector2(0.078, -0.04)], Vector3.ZERO, Color("ffc21a"), 20)
	for i in 7:
		m.cyl(0.02, 0.045, Vector3(cos(i * 0.898) * 0.085, 0.022, sin(i * 0.898) * 0.085), Color("ffc21a"), 0.0, Vector3.ZERO, 0.003, 8)
		m.sphere(0.009, Vector3(cos(i * 0.898) * 0.085, 0.046, sin(i * 0.898) * 0.085), [Pal.RED, Pal.TEAL][i % 2], Vector3.ONE, 8)
