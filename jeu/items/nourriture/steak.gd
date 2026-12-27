extends ItemDef
# Steak

func _init() -> void:
	title = "Steak"
	food = true
	cyl(0.055, 0.026)
	cook = true
	mass = 0.15
	sound = "flap"

func build(m: MeshKit) -> void:
	m.cyl(0.055, 0.026, Vector3.ZERO, Color("d9606a"), 0.01)
	for i in 3:
		m.box(Vector3(0.08, 0.004, 0.007), Vector3(0, 0.013, (i - 1) * 0.027), Color("b84852"), 0.002)
