extends ItemDef
# Magazine

func _init() -> void:
	title = "Magazine"
	box(0.15, 0.012, 0.2)
	price = 3.0
	mass = 0.1
	sound = "papier"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.15, 0.011, 0.2), Vector3.ZERO, Pal.PURPLE, 0.002)
	m.box(Vector3(0.13, 0.002, 0.035), Vector3(0, 0.0055, -0.07), Pal.YELLOW, 0.0)
	m.sphere(0.035, Vector3(0, 0.006, 0.02), Pal.ORANGE, Vector3(1, 0.1, 1.2), 12)
