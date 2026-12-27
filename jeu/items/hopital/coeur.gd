extends ItemDef
# Cœur neuf

func _init() -> void:
	title = "Cœur neuf"
	box(0.11, 0.11, 0.07)
	mass = 0.2
	sound = "flap"

func build(m: MeshKit) -> void:
	for s in [-1, 1]:
		m.sphere(0.034, Vector3(s * 0.024, 0.016, 0), Pal.RED)
	m.cyl(0.054, 0.062, Vector3(0, -0.022, 0), Pal.RED, 0.004, Vector3(180, 0, 0), 0.004, 16)
	m.cyl(0.012, 0.03, Vector3(0.012, 0.055, 0), Pal.BLUE, 0.003, Vector3(0, 0, -20))
	m.cyl(0.01, 0.025, Vector3(-0.022, 0.052, 0), Pal.BLUE, 0.003, Vector3(0, 0, 20))
