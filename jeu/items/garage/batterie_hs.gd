extends ItemDef
# Batterie morte

func _init() -> void:
	title = "Batterie morte"
	box(0.15, 0.11, 0.1)
	mass = 0.6
	sound = "metal"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.15, 0.09, 0.1), Vector3(0, -0.01, 0), Pal.INK, 0.008)
	m.box(Vector3(0.152, 0.035, 0.102), Vector3(0, -0.012, 0), Color("7d6a55"), 0.006)
	m.cyl(0.013, 0.025, Vector3(-0.045, 0.045, 0), Pal.RED, 0.003)
	m.cyl(0.013, 0.025, Vector3(0.045, 0.045, 0), Pal.BLUE, 0.003)
	m.sphere(0.02, Vector3(0.02, 0.04, 0.03), Pal.DARK, Vector3(1.4, 0.5, 1), 9)
