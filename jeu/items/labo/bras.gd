extends ItemDef
# Bras de rechange

func _init() -> void:
	title = "Bras de rechange"
	box(0.18, 0.05, 0.05)
	mass = 0.15
	sound = "flap"

func build(m: MeshKit) -> void:
	m.capsule(0.02, 0.12, Vector3(-0.02, 0, 0), Pal.LIME.darkened(0.12), Vector3(0, 0, 90))
	m.sphere(0.028, Vector3(0.055, 0, 0), Pal.LIME)
	for i in 3:
		m.capsule(0.009, 0.035, Vector3(0.085, 0, (i - 1) * 0.018), Pal.LIME, Vector3(0, 0, 90), 8)
