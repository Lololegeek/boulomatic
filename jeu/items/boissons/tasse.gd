extends ItemDef
# Tasse

func _init() -> void:
	title = "Tasse"
	drink = true
	cyl(0.036, 0.08)
	mass = 0.18
	sound = "assiette"

func build(m: MeshKit) -> void:
	m.bowl(0.032, 0.037, 0.08, Vector3(0, -0.04, 0), Pal.YELLOW, Pal.WHITE)
	m.torus(0.02, 0.006, Vector3(0.05, 0, 0), Pal.YELLOW, Vector3(90, 0, 0), 12)
