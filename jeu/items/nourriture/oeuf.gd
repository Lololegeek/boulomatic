extends ItemDef
# Œuf

func _init() -> void:
	title = "Œuf"
	food = true
	ball(0.03)
	mass = 0.06

func build(m: MeshKit) -> void:
	m.sphere(0.03, Vector3.ZERO, Color("fbe6cf"), Vector3(0.95, 1.25, 0.95))
