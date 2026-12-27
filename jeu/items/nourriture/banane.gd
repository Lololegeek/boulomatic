extends ItemDef
# Banane

func _init() -> void:
	title = "Banane"
	food = true
	box(0.15, 0.04, 0.05)
	mass = 0.1
	sound = "flap"

func build(m: MeshKit) -> void:
	for i in 6:
		var a := (i - 2.5) * 0.36
		m.capsule(0.017, 0.048, Vector3(sin(a) * 0.075, 0.055 - cos(a) * 0.065, 0), Pal.YELLOW, Vector3(0, 0, 90 + rad_to_deg(a)), 9)
	m.sphere(0.01, Vector3(0.074, 0.028, 0), Pal.BROWN, Vector3.ONE, 7)
