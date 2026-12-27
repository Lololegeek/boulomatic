extends ItemDef
# Ketchup

func _init() -> void:
	title = "Ketchup"
	cyl(0.03, 0.18)
	tool = "res://tools/squirt.gd"
	mass = 0.2
	extra = {"liquide": "ketchup", "couleur": Pal.RED}

func build(m: MeshKit) -> void:
	m.cyl(0.03, 0.12, Vector3(0, -0.03, 0), Pal.RED, 0.012)
	m.cyl(0.02, 0.03, Vector3(0, 0.04, 0), Pal.WHITE, 0.005)
	m.cyl(0.014, 0.04, Vector3(0, 0.07, 0), Pal.RED.darkened(0.15), 0.002, Vector3.ZERO, 0.004)
	m.box(Vector3(0.036, 0.04, 0.01), Vector3(0, -0.03, 0.026), Pal.WHITE, 0.004)
