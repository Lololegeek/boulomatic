extends ItemDef
# Rondelle de tomate

func _init() -> void:
	title = "Rondelle de tomate"
	food = true
	cyl(0.04, 0.014)
	mass = 0.04
	sound = "flap"

func build(m: MeshKit) -> void:
	m.cyl(0.041, 0.014, Vector3.ZERO, Pal.RED, 0.004)
	for i in 5:
		m.sphere(0.009, Vector3(sin(i * 1.257) * 0.022, 0.005, cos(i * 1.257) * 0.022), Color("ff9d7a"), Vector3(1, 0.4, 1), 8)
