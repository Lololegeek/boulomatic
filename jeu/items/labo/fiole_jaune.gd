extends ItemDef
# Fiole jaune

func _init() -> void:
	title = "Fiole jaune"
	cyl(0.036, 0.11)
	drink = true
	mass = 0.12
	sound = "assiette"

func build(m: MeshKit) -> void:
	m.sphere(0.036, Vector3(0, -0.019, 0), Pal.YELLOW)
	m.cyl(0.013, 0.05, Vector3(0, 0.03, 0), Color("d5f0f2"), 0.003)
	m.cyl(0.014, 0.018, Vector3(0, 0.052, 0), Pal.WOOD, 0.004)
