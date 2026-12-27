extends ItemDef
# Portion de frites

func _init() -> void:
	title = "Portion de frites"
	food = true
	box(0.1, 0.05, 0.09)
	cook = true
	mass = 0.1
	sound = "flap"

func build(m: MeshKit) -> void:
	for i in 14:
		m.box(Vector3(0.012, 0.085, 0.012), Vector3(fmod(i * 0.031, 0.075) - 0.037, fmod(i * 0.017, 0.03) - 0.012, fmod(i * 0.023, 0.06) - 0.03), Color("ffe08a"), 0.003, Vector3(i * 47 % 60 + 50, i * 71 % 180, 0))
