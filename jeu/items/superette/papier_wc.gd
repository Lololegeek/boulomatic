extends ItemDef
# Papier toilette

func _init() -> void:
	title = "Papier toilette"
	cyl(0.05, 0.09)
	price = 1.0
	mass = 0.06
	sound = "papier"

func build(m: MeshKit) -> void:
	m.lathe([Vector2(0.02, -0.045), Vector2(0.05, -0.045), Vector2(0.05, 0.045), Vector2(0.02, 0.045), Vector2(0.02, -0.045)], Vector3.ZERO, Pal.WHITE, 18)
