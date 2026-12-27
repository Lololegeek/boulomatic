extends ItemDef
# Tomate

func _init() -> void:
	title = "Tomate"
	food = true
	ball(0.04)
	cut = "tomate_t"
	mass = 0.12
	sound = "flap"

func build(m: MeshKit) -> void:
	m.sphere(0.041, Vector3.ZERO, Pal.RED, Vector3(1.05, 0.9, 1.05))
	for i in 5:
		m.box(Vector3(0.008, 0.004, 0.026), Vector3(sin(i * 1.257) * 0.013, 0.036, cos(i * 1.257) * 0.013), Pal.GREEN, 0.002, Vector3(12, rad_to_deg(i * 1.257), 0))
