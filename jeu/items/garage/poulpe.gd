extends ItemDef
# Poulpe

func _init() -> void:
	title = "Poulpe"
	cyl(0.06, 0.12)
	mass = 0.25
	sound = "flap"
	price = 9.0

func build(m: MeshKit) -> void:
	m.sphere(0.052, Vector3(0, 0.015, 0), Pal.PURPLE, Vector3(1, 1.1, 1))
	for i in 8:
		m.capsule(0.012, 0.075, Vector3(cos(i * PI / 4) * 0.045, -0.042, sin(i * PI / 4) * 0.045), Pal.PURPLE.lightened(0.1), Vector3(sin(i * PI / 4) * -62, 0, cos(i * PI / 4) * 62), 8)
	for s in [-1, 1]:
		m.sphere(0.017, Vector3(s * 0.02, 0.028, 0.044), Pal.WHITE, Vector3.ONE, 10)
		m.sphere(0.008, Vector3(s * 0.02, 0.028, 0.058), Pal.INK, Vector3.ONE, 8)
