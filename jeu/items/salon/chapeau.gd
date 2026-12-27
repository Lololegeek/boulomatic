extends ItemDef
# Chapeau de cow-boy

func _init() -> void:
	title = "Chapeau de cow-boy"
	cyl(0.12, 0.09)
	mass = 0.12
	sound = "flap"

func build(m: MeshKit) -> void:
	m.lathe([Vector2(0, -0.04), Vector2(0.09, -0.04), Vector2(0.125, -0.02), Vector2(0.122, -0.014), Vector2(0.075, -0.032)], Vector3.ZERO, Pal.BROWN, 20, Vector3.ZERO, true)
	m.cyl(0.075, 0.09, Vector3(0, 0.008, 0), Pal.BROWN, 0.02, Vector3.ZERO, 0.06)
	m.cyl(0.0765, 0.018, Vector3(0, -0.024, 0), Pal.RED, 0.002)
