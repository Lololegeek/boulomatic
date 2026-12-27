extends ItemDef
# Bidon d'huile

func _init() -> void:
	title = "Bidon d'huile"
	box(0.12, 0.17, 0.07)
	tool = "res://tools/squirt.gd"
	mass = 0.4
	sound = "metal"
	extra = {"liquide": "huile", "couleur": Color("3b3226")}

func build(m: MeshKit) -> void:
	m.box(Vector3(0.11, 0.13, 0.07), Vector3(0, -0.02, 0), Pal.GREEN, 0.014)
	m.cyl(0.014, 0.05, Vector3(-0.03, 0.065, 0), Pal.YELLOW, 0.003, Vector3.ZERO, 0.008)
	m.torus(0.022, 0.006, Vector3(0.025, 0.05, 0), Pal.GREEN.darkened(0.2), Vector3(90, 0, 0), 12)
	m.sphere(0.022, Vector3(0, -0.02, 0.034), Pal.INK, Vector3(0.8, 1.2, 0.3), 10)
