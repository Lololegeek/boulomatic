extends ItemDef
# Œuf au plat

func _init() -> void:
	title = "Œuf au plat"
	food = true
	cyl(0.055, 0.018)
	cook = true
	mass = 0.08
	sound = "flap"

func build(m: MeshKit) -> void:
	m.cyl(0.055, 0.009, Vector3(0, -0.004, 0), Pal.WHITE, 0.004)
	m.cyl(0.035, 0.009, Vector3(0.028, -0.004, 0.018), Pal.WHITE, 0.004)
	m.sphere(0.021, Vector3(0, 0.002, 0), Pal.YELLOW, Vector3(1, 0.75, 1))
