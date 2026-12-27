extends ItemDef
# Combiné

func _init() -> void:
	title = "Combiné"
	box(0.2, 0.05, 0.055)
	mass = 0.15
	sound = "metal"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.15, 0.024, 0.035), Vector3(0, 0.012, 0), Pal.RED, 0.011)
	for s in [-1, 1]:
		m.cyl(0.028, 0.034, Vector3(s * 0.075, -0.004, 0), Pal.RED, 0.008)
