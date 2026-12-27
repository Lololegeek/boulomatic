extends ItemDef
# Tranche de pain

func _init() -> void:
	title = "Tranche de pain"
	food = true
	box(0.11, 0.022, 0.1)
	cook = true
	mass = 0.08
	sound = "flap"

func build(m: MeshKit) -> void:
	m.box(Vector3(0.108, 0.022, 0.088), Vector3(0, 0, 0.004), Color("c98a48"), 0.01)
	m.box(Vector3(0.094, 0.0235, 0.074), Vector3(0, 0, 0.004), Pal.BREAD.lightened(0.25), 0.006)
	m.cyl(0.03, 0.022, Vector3(-0.028, 0, -0.038), Color("c98a48"), 0.008)
	m.cyl(0.03, 0.022, Vector3(0.028, 0, -0.038), Color("c98a48"), 0.008)
