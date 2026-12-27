extends ItemDef
# Photo souvenir

func _init() -> void:
	title = "Photo souvenir"
	box(0.12, 0.006, 0.12)
	mass = 0.03
	sound = "papier"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.12, 0.005, 0.12), Vector3.ZERO, Pal.WHITE, 0.002)
	m.box(Vector3(0.1, 0.002, 0.08), Vector3(0, 0.0028, -0.01), Pal.SKY, 0.0)
	m.sphere(0.018, Vector3(0, 0.003, -0.005), Pal.ORANGE, Vector3(1, 0.12, 1.3), 10)
