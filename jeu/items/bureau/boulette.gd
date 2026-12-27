extends ItemDef
# Boulette de papier

func _init() -> void:
	title = "Boulette de papier"
	ball(0.032)
	mass = 0.04
	sound = "papier"

func build(m: MeshKit) -> void:
	for i in 5:
		m.box(Vector3(0.042, 0.042, 0.042), Vector3.ZERO, Pal.WHITE.darkened(0.03 * i), 0.004, Vector3(i * 37, i * 53, i * 71))
