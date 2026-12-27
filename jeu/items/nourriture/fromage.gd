extends ItemDef
# Fromage

func _init() -> void:
	title = "Fromage"
	food = true
	box(0.1, 0.012, 0.1)
	mass = 0.05
	sound = "flap"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.1, 0.011, 0.1), Vector3.ZERO, Color("ffc02e"), 0.004)
	for p in [Vector3(0.02, 0.0052, 0.02), Vector3(-0.025, 0.0052, -0.01), Vector3(0.015, 0.0052, -0.03)]:
		m.cyl(0.009, 0.002, p, Color("e39a12"), 0.0)
