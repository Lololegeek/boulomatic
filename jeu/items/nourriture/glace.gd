extends ItemDef
# Glace

func _init() -> void:
	title = "Glace"
	food = true
	cyl(0.03, 0.14)
	price = 3.0
	mass = 0.08
	sound = "flap"

func build(m: MeshKit) -> void:
	m.cyl(0.006, 0.075, Vector3(0, -0.03, 0), Color("d99a4e"), 0.002, Vector3.ZERO, 0.028)
	m.sphere(0.032, Vector3(0, 0.022, 0), Pal.PINK)
	m.sphere(0.026, Vector3(0, 0.054, 0), Pal.MINT)
	m.sphere(0.008, Vector3(0, 0.082, 0), Pal.RED, Vector3.ONE, 8)
