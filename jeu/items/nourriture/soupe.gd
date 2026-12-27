extends ItemDef
# Bol de soupe

func _init() -> void:
	title = "Bol de soupe"
	food = true
	cyl(0.065, 0.06)
	mass = 0.3
	sound = "assiette"

func build(m: MeshKit) -> void:
	m.bowl(0.035, 0.066, 0.06, Vector3(0, -0.03, 0), Pal.SKY, Pal.WHITE)
	m.cyl(0.056, 0.006, Vector3(0, 0.017, 0), Pal.WHITE, 0.0)
