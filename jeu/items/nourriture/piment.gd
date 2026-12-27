extends ItemDef
# Piment de la mort

func _init() -> void:
	title = "Piment de la mort"
	food = true
	box(0.09, 0.03, 0.03)
	mass = 0.03
	sound = "flap"

func build(m: MeshKit) -> void:
	m.cyl(0.013, 0.075, Vector3(-0.005, 0, 0), Color("f0281e"), 0.004, Vector3(0, 0, 90), 0.002)
	m.cyl(0.012, 0.012, Vector3(0.036, 0, 0), Pal.GREEN, 0.004, Vector3(0, 0, 90))
