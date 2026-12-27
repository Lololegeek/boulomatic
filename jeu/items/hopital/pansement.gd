extends ItemDef
# Pansement

func _init() -> void:
	title = "Pansement"
	box(0.12, 0.012, 0.045)
	mass = 0.02
	sound = "papier"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.12, 0.006, 0.042), Vector3.ZERO, Color("f0b48a"), 0.003)
	m.box(Vector3(0.042, 0.009, 0.036), Vector3.ZERO, Pal.CREAM, 0.003)
