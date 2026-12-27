extends ItemDef
# Œil en stock

func _init() -> void:
	title = "Œil en stock"
	ball(0.035)
	mass = 0.06
	sound = "flap"
	food = true

func build(m: MeshKit) -> void:
	m.sphere(0.035, Vector3.ZERO, Pal.WHITE)
	m.sphere(0.018, Vector3(0, 0, 0.022), Pal.TEAL, Vector3(1, 1, 0.8), 12)
	m.sphere(0.01, Vector3(0, 0, 0.032), Pal.INK, Vector3(1, 1, 0.8), 9)
