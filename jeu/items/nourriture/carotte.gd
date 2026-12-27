extends ItemDef
# Carotte

func _init() -> void:
	title = "Carotte"
	food = true
	box(0.15, 0.034, 0.034)
	mass = 0.1

func build(m: MeshKit) -> void:
	m.cyl(0.018, 0.12, Vector3(-0.012, 0, 0), Pal.ORANGE, 0.004, Vector3(0, 0, 90), 0.005)
	for i in 3:
		m.capsule(0.006, 0.05, Vector3(0.066, 0.004 * (i - 1), 0.006 * (i - 1)), Pal.GREEN, Vector3(0, (i - 1) * 16, 90 + (i - 1) * 14), 7)
