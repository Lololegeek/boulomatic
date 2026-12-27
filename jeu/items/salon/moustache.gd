extends ItemDef
# Moustache postiche

func _init() -> void:
	title = "Moustache postiche"
	box(0.15, 0.04, 0.03)
	mass = 0.03
	sound = "flap"

func build(m: MeshKit) -> void:
	for s in [-1, 1]:
		m.sphere(0.02, Vector3(s * 0.018, 0, 0), Pal.BROWN.darkened(0.3), Vector3(1.3, 0.8, 0.7), 10)
		m.cyl(0.015, 0.055, Vector3(s * 0.05, 0.006, 0), Pal.BROWN.darkened(0.3), 0.002, Vector3(0, 0, s * -72), 0.003, 9)
