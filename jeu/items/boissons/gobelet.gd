extends ItemDef
# Gobelet

func _init() -> void:
	title = "Gobelet"
	drink = true
	cyl(0.04, 0.12)
	mass = 0.1
	price = 2.0

func build(m: MeshKit) -> void:
	m.bowl(0.03, 0.041, 0.12, Vector3(0, -0.06, 0), Pal.PINK, Pal.WHITE)
	m.lathe([Vector2(0.0355, -0.01), Vector2(0.0385, 0.03)], Vector3.ZERO, Pal.WHITE, 18)
