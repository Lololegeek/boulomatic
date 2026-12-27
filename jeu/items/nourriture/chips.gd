extends ItemDef
# Chips

func _init() -> void:
	title = "Chips"
	food = true
	box(0.11, 0.15, 0.05)
	price = 2.0
	mass = 0.06
	sound = "papier"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.11, 0.13, 0.048), Vector3.ZERO, Pal.ORANGE, 0.022)
	m.box(Vector3(0.112, 0.014, 0.01), Vector3(0, 0.069, 0), Pal.YELLOW, 0.003)
	m.box(Vector3(0.112, 0.014, 0.01), Vector3(0, -0.069, 0), Pal.YELLOW, 0.003)
	m.cyl(0.034, 0.006, Vector3(0, 0.004, 0.024), Pal.YELLOW, 0.002, Vector3(90, 0, 0))
	m.sphere(0.02, Vector3(0, 0.004, 0.027), Color("e8a83a"), Vector3(1.2, 0.8, 0.3), 9)
