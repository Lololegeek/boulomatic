extends ItemDef
# Bougie

func _init() -> void:
	title = "Bougie"
	cyl(0.008, 0.07)
	mass = 0.02

func build(m: MeshKit) -> void:
	m.cyl(0.0075, 0.06, Vector3(0, -0.005, 0), Pal.SKY, 0.002)
	m.sphere(0.007, Vector3(0, 0.034, 0), Pal.ORANGE, Vector3(1, 1.6, 1), 8)
