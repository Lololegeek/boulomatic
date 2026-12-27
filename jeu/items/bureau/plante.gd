extends ItemDef
# Plante verte

func _init() -> void:
	title = "Plante verte"
	cyl(0.045, 0.16)
	mass = 0.3
	food = true

func build(m: MeshKit) -> void:
	m.bowl(0.032, 0.045, 0.06, Vector3(0, -0.08, 0), Pal.ORANGE, Pal.BROWN)
	for i in 7:
		m.capsule(0.013, 0.11, Vector3(cos(i * 0.9) * 0.025, 0.02 + 0.005 * (i % 3), sin(i * 0.9) * 0.025), [Pal.GREEN, Color("3f9a48")][i % 2], Vector3(sin(i * 0.9) * 26, 0, -cos(i * 0.9) * 26), 8)
