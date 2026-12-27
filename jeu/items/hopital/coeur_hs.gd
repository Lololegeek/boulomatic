extends ItemDef
# Cœur rouillé

func _init() -> void:
	title = "Cœur rouillé"
	box(0.11, 0.11, 0.07)
	mass = 0.2
	sound = "metal"

func build(m: MeshKit) -> void:
	for s in [-1, 1]:
		m.sphere(0.034, Vector3(s * 0.024, 0.016, 0), Color("8a6248"))
	m.cyl(0.054, 0.062, Vector3(0, -0.022, 0), Color("8a6248"), 0.004, Vector3(180, 0, 0), 0.004, 16)
	m.cyl(0.012, 0.03, Vector3(0.012, 0.055, 0), Pal.DARK, 0.003, Vector3(0, 0, -20))
	m.cyl(0.01, 0.025, Vector3(-0.022, 0.052, 0), Pal.DARK, 0.003, Vector3(0, 0, 20))
	m.box(Vector3(0.05, 0.008, 0.01), Vector3(0, 0, 0.036), Pal.INK, 0.002, Vector3(0, 0, 40))
	m.box(Vector3(0.05, 0.008, 0.01), Vector3(0, 0, 0.036), Pal.INK, 0.002, Vector3(0, 0, -40))
