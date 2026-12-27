extends ItemDef
# Agrafeuse

func _init() -> void:
	title = "Agrafeuse"
	box(0.04, 0.05, 0.15)
	mass = 0.2
	sound = "metal"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.036, 0.012, 0.15), Vector3(0, -0.018, 0), Pal.INK, 0.004)
	m.box(Vector3(0.034, 0.022, 0.14), Vector3(0, 0.008, 0.004), Pal.BLUE, 0.01, Vector3(6, 0, 0))
