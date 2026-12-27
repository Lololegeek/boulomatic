extends ItemDef
# Pièce de 1

func _init() -> void:
	title = "Pièce de 1"
	cyl(0.022, 0.007)
	mass = 0.03
	sound = "piece"
	extra = {"valeur": 1}

func build(m: MeshKit) -> void:
	m.cyl(0.022, 0.007, Vector3.ZERO, Color("ffc21a"), 0.002)
	m.cyl(0.015, 0.0082, Vector3.ZERO, Color("ffdc6b"), 0.001)
