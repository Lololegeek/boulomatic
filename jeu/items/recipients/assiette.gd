extends ItemDef
# Assiette

func _init() -> void:
	title = "Assiette"
	cyl(0.1, 0.02)
	stack = "on"
	mass = 0.25
	sound = "assiette"

func build(m: MeshKit) -> void:
	m.lathe([Vector2(0, -0.01), Vector2(0.06, -0.01), Vector2(0.1, 0.008), Vector2(0.098, 0.012), Vector2(0.064, -0.002), Vector2(0, -0.002)], Vector3.ZERO, Pal.WHITE, 24)
	m.lathe([Vector2(0.094, 0.0105), Vector2(0.084, 0.0065)], Vector3(0, 0.0006, 0), Pal.TEAL, 24)
