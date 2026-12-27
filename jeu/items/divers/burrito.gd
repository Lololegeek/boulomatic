extends ItemDef
# Burrito de sortie

func _init() -> void:
	title = "Burrito de sortie"
	box(0.15, 0.05, 0.05)
	food = true
	mass = 0.2
	sound = "flap"

func build(m: MeshKit) -> void:
	m.capsule(0.026, 0.15, Vector3.ZERO, Pal.BREAD.lightened(0.15), Vector3(0, 0, 90))
	m.cyl(0.027, 0.07, Vector3(-0.035, 0, 0), Pal.GREY, 0.004, Vector3(0, 0, 90))
