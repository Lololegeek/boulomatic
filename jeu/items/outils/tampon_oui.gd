extends ItemDef
# Tampon OUI

func _init() -> void:
	title = "Tampon OUI"
	box(0.07, 0.1, 0.05)
	tool = "res://tools/stamp.gd"
	mass = 0.2
	extra = {"marque": "oui", "couleur": Pal.GREEN}

func build(m: MeshKit) -> void:
	m.box(Vector3(0.07, 0.025, 0.05), Vector3(0, -0.037, 0), Pal.GREEN, 0.005)
	m.cyl(0.012, 0.045, Vector3(0, -0.005, 0), Pal.WOOD, 0.002)
	m.sphere(0.024, Vector3(0, 0.03, 0), Pal.WOOD, Vector3(1, 0.85, 1))
