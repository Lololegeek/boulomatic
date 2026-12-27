extends ItemDef
# Saucisse

func _init() -> void:
	title = "Saucisse"
	food = true
	box(0.15, 0.034, 0.034)
	cook = true
	mass = 0.1
	sound = "flap"

func build(m: MeshKit) -> void:
	m.capsule(0.017, 0.15, Vector3.ZERO, Color("e8806a"), Vector3(0, 0, 90))
