extends ItemDef
# Pomme

func _init() -> void:
	title = "Pomme"
	food = true
	ball(0.038)
	mass = 0.12

func build(m: MeshKit) -> void:
	m.sphere(0.039, Vector3.ZERO, Color("e2433d"), Vector3(1.05, 0.95, 1.05))
	m.cyl(0.003, 0.022, Vector3(0, 0.042, 0), Pal.BROWN, 0.001)
	m.sphere(0.012, Vector3(0.012, 0.045, 0), Pal.GREEN, Vector3(1.2, 0.3, 0.7), 8)
