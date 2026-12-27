extends ItemDef
# Fricadelle

func _init() -> void:
	title = "Fricadelle"
	food = true
	box(0.16, 0.03, 0.03)
	cook = true
	mass = 0.1
	sound = "flap"

func build(m: MeshKit) -> void:
	m.cyl(0.015, 0.16, Vector3.ZERO, Color("d9a066"), 0.006, Vector3(0, 0, 90))
	for i in 5:
		m.torus(0.0145, 0.002, Vector3((i - 2) * 0.03, 0, 0), Color("b87c42"), Vector3(0, 0, 90), 10)
