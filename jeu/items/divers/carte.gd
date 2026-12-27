extends ItemDef
# Carte de pointage

func _init() -> void:
	title = "Carte de pointage"
	box(0.13, 0.012, 0.18)
	mass = 0.08
	sound = "papier"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.13, 0.01, 0.18), Vector3.ZERO, Pal.CREAM, 0.004)
	m.cyl(0.008, 0.012, Vector3(0, 0, -0.078), Pal.INK, 0.0)
