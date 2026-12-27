extends ItemDef
# Dossier TOP SECRET

func _init() -> void:
	title = "Dossier TOP SECRET"
	box(0.17, 0.016, 0.22)
	mass = 0.12
	sound = "papier"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.17, 0.014, 0.22), Vector3.ZERO, Pal.RED, 0.003)
	m.box(Vector3(0.05, 0.012, 0.02), Vector3(-0.05, 0, -0.115), Pal.RED, 0.003)
	m.box(Vector3(0.12, 0.002, 0.05), Vector3(0, 0.0075, -0.02), Pal.WHITE, 0.0)
	m.box(Vector3(0.09, 0.002, 0.012), Vector3(0, 0.0088, -0.02), Pal.INK, 0.0)
