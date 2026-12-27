extends ItemDef
# Salade

func _init() -> void:
	title = "Salade"
	food = true
	cyl(0.055, 0.02)
	mass = 0.04
	sound = "flap"

func build(m: MeshKit) -> void:
	for i in 7:
		var a := i * 0.9
		m.sphere(0.03, Vector3(cos(a) * 0.03, 0.002 * (i % 3), sin(a) * 0.03), [Pal.GREEN, Pal.LIME][i % 2], Vector3(1, 0.32, 1), 9)
