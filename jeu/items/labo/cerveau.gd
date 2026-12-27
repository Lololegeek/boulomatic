extends ItemDef
# Cerveau

func _init() -> void:
	title = "Cerveau"
	box(0.11, 0.08, 0.1)
	mass = 0.2
	sound = "flap"
	food = true

func build(m: MeshKit) -> void:
	for i in 9:
		m.sphere(0.027, Vector3(((i % 3) - 1) * 0.026, 0.006 * (i % 2), (floorf(i / 3.0) - 1) * 0.024), Pal.PINK.darkened(0.07 * (i % 2)), Vector3(1, 1.15, 1), 9)
