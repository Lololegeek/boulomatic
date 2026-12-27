class_name Scanner
extends Machine
# Caisse : on passe les articles sur la vitre, bip.
signal scanned(item: Item)
var zone: Zone
var total := 0.0
var count := 0
var screen: Label3D
var ray: MeshInstance3D

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.26, 0.03, 0.24), Vector3(0, 0.015, 0.02), Pal.STEEL, 0.01)
	m.box(Vector3(0.18, 0.008, 0.14), Vector3(0, 0.03, 0.02), Pal.INK, 0.002)
	m.box(Vector3(0.3, 0.2, 0.1), Vector3(-0.3, 0.12, -0.08), Pal.PURPLE, 0.025)
	m.box(Vector3(0.3, 0.06, 0.26), Vector3(-0.3, 0.03, 0.0), Pal.PURPLE.darkened(0.15), 0.015)
	m.box(Vector3(0.25, 0.12, 0.01), Vector3(-0.3, 0.14, -0.026), Pal.INK, 0.006)
	add_child(m.node())
	solid(Vector3(0.26, 0.03, 0.24), Vector3(0, 0.015, 0.02))
	solid(Vector3(0.3, 0.2, 0.14), Vector3(-0.3, 0.1, -0.08))
	screen = title("0 €", Vector3(-0.3, 0.14, -0.019), 0.055, Pal.LIME)
	ray = MeshKit.new().box(Vector3(0.16, 0.003, 0.008), Vector3(0, 0.036, 0.02), Pal.RED, 0.0).node(false)
	add_child(ray)
	zone = Zone.make(self, Vector3(0, 0.12, 0.02), Vector3(0.24, 0.2, 0.22))

func reset() -> void:
	total = 0.0
	count = 0
	screen.text = "0 €"

func _physics_process(_dt: float) -> void:
	for x in zone.items(true):
		if x.def.price <= 0.0 or x.tags.has("scanne") or x.pin_owner:
			continue
		x.tags["scanne"] = true
		total += x.def.price
		count += 1
		screen.text = "%d €" % int(total)
		Sfx.play("bip", global_position)
		if x.holder:
			x.holder.rumble(0.5, 0.06)
		scanned.emit(x)
