extends ItemDef
# Champignon

func _init() -> void:
	title = "Champignon"
	food = true
	cyl(0.036, 0.06)
	mass = 0.05
	sound = "flap"

func build(m: MeshKit) -> void:
	m.cyl(0.014, 0.04, Vector3(0, -0.012, 0), Pal.CREAM, 0.004, Vector3.ZERO, 0.011)
	m.lathe([Vector2(0, 0.004), Vector2(0.036, 0.006), Vector2(0.033, 0.018), Vector2(0.02, 0.029), Vector2(0, 0.032)], Vector3.ZERO, Pal.RED, 16, Vector3.ZERO, true)
	for i in 4:
		m.sphere(0.006, Vector3(cos(i * 1.6) * 0.02, 0.026, sin(i * 1.6) * 0.02), Pal.WHITE, Vector3(1, 0.6, 1), 7)
