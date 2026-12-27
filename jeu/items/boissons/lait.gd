extends ItemDef
# Lait

func _init() -> void:
	title = "Lait"
	drink = true
	box(0.07, 0.15, 0.07)
	price = 2.0
	mass = 0.3

func build(m: MeshKit) -> void:
	m.box(Vector3(0.07, 0.11, 0.07), Vector3(0, -0.02, 0), Pal.WHITE, 0.005)
	m.box(Vector3(0.0705, 0.04, 0.0705), Vector3(0, -0.03, 0), Pal.BLUE, 0.005)
	m.box(Vector3(0.07, 0.045, 0.022), Vector3(0, 0.05, 0), Pal.WHITE, 0.008)
