extends ItemDef
# Dossier

func _init() -> void:
	title = "Dossier"
	box(0.17, 0.016, 0.22)
	mass = 0.12
	sound = "papier"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.17, 0.012, 0.22), Vector3.ZERO, Color("f3c46b"), 0.003)
	m.box(Vector3(0.05, 0.012, 0.02), Vector3(-0.05, 0, -0.115), Color("f3c46b"), 0.003)
	m.box(Vector3(0.15, 0.004, 0.2), Vector3(0, 0.0065, 0.002), Pal.WHITE, 0.001)
	for i in 5:
		m.box(Vector3(0.1 - 0.02 * (i % 2), 0.001, 0.006), Vector3(-0.01 - 0.01 * (i % 2), 0.009, -0.07 + i * 0.022), Pal.GREY, 0.0)
