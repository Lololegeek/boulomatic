extends ItemDef
# Seringue d'huile

func _init() -> void:
	title = "Seringue d'huile"
	box(0.04, 0.04, 0.22)
	tool = "res://tools/squirt.gd"
	mass = 0.1
	extra = {"liquide": "vaccin", "couleur": Pal.LIME}
	grip = MeshKit.at(Vector3(-0.03, 0, -0.05), Vector3(10, 0, 0))

func build(m: MeshKit) -> void:
	m.cyl(0.018, 0.12, Vector3(0, 0, 0), Color("cfeff2"), 0.004, Vector3(90, 0, 0))
	m.cyl(0.014, 0.07, Vector3(0, 0, -0.02), Pal.LIME, 0.002, Vector3(90, 0, 0))
	m.cyl(0.003, 0.06, Vector3(0, 0, -0.085), Pal.GREY, 0.001, Vector3(90, 0, 0))
	m.cyl(0.006, 0.05, Vector3(0, 0, 0.08), Pal.WHITE, 0.001, Vector3(90, 0, 0))
	m.cyl(0.02, 0.008, Vector3(0, 0, 0.105), Pal.RED, 0.002, Vector3(90, 0, 0))
