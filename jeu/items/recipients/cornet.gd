extends ItemDef
# Cornet à frites

func _init() -> void:
	title = "Cornet à frites"
	cyl(0.055, 0.13)
	stack = "in"
	mass = 0.05
	sound = "papier"

func build(m: MeshKit) -> void:
	m.bowl(0.022, 0.056, 0.13, Vector3(0, -0.065, 0), Pal.RED, Pal.CREAM, 0.004)
	m.lathe([Vector2(0.034, -0.02), Vector2(0.044, 0.02)], Vector3(0.0, 0, 0), Pal.CREAM, 18)
