extends ItemDef
# Potion

func _init() -> void:
	title = "Potion"
	cyl(0.04, 0.13)
	drink = true
	mass = 0.15
	sound = "assiette"

func build(m: MeshKit) -> void:
	m.lathe([Vector2(0, -0.065), Vector2(0.04, -0.065), Vector2(0.034, -0.01), Vector2(0.014, 0.025), Vector2(0.014, 0.05)], Vector3.ZERO, Pal.WHITE, 18, Vector3.ZERO, true)
	m.cyl(0.018, 0.02, Vector3(0, 0.055, 0), Pal.GREY, 0.005)
