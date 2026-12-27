extends ItemDef
# Soda

func _init() -> void:
	title = "Soda"
	drink = true
	cyl(0.033, 0.12)
	price = 1.0
	mass = 0.2
	sound = "canette"

func build(m: MeshKit) -> void:
	m.cyl(0.033, 0.12, Vector3.ZERO, Pal.TEAL, 0.007)
	m.cyl(0.0335, 0.04, Vector3.ZERO, Pal.WHITE, 0.0)
	m.sphere(0.016, Vector3(0, 0, 0.026), Pal.RED, Vector3(1, 1, 0.6), 10)
	m.cyl(0.027, 0.004, Vector3(0, 0.0595, 0), Pal.GREY, 0.001)
