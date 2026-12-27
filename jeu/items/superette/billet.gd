extends ItemDef
# Billet de 5

func _init() -> void:
	title = "Billet de 5"
	box(0.13, 0.008, 0.065)
	mass = 0.02
	sound = "papier"
	extra = {"valeur": 5}

func build(m: MeshKit) -> void:
	m.box(Vector3(0.13, 0.006, 0.065), Vector3.ZERO, Pal.GREEN.lightened(0.2), 0.002)
	m.cyl(0.02, 0.008, Vector3.ZERO, Pal.WHITE, 0.001)
	m.box(Vector3(0.006, 0.0092, 0.024), Vector3.ZERO, Pal.GREEN.darkened(0.2), 0.001)
