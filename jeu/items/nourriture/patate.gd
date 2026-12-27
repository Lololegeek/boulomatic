extends ItemDef
# Patate

func _init() -> void:
	title = "Patate"
	food = true
	ball(0.042)
	mass = 0.18

func build(m: MeshKit) -> void:
	m.sphere(0.042, Vector3.ZERO, Color("c99a5b"), Vector3(1.2, 0.85, 0.9))
	for p in [Vector3(0.03, 0.022, 0.02), Vector3(-0.02, 0.025, 0.022), Vector3(0.0, 0.01, -0.035)]:
		m.sphere(0.005, p, Color("8f6632"), Vector3.ONE, 6)
