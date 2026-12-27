extends ItemDef
# Ver de terre

func _init() -> void:
	title = "Ver de terre"
	box(0.1, 0.025, 0.04)
	mass = 0.03
	sound = "flap"
	food = true

func build(m: MeshKit) -> void:
	for i in 6:
		m.sphere(0.012, Vector3((i - 2.5) * 0.016, 0, sin(i * 1.4) * 0.01), Pal.PINK.darkened(0.12 * (i % 2)), Vector3.ONE, 8)
