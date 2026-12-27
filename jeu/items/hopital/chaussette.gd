extends ItemDef
# Chaussette perdue

func _init() -> void:
	title = "Chaussette perdue"
	box(0.09, 0.13, 0.05)
	mass = 0.05
	sound = "flap"

func build(m: MeshKit) -> void:
	m.capsule(0.022, 0.1, Vector3(-0.015, 0.02, 0), Pal.TEAL, Vector3.ZERO)
	m.capsule(0.022, 0.085, Vector3(0.012, -0.036, 0), Pal.TEAL, Vector3(0, 0, 80))
	m.torus(0.02, 0.006, Vector3(-0.015, 0.062, 0), Pal.RED, Vector3.ZERO, 12)
