class_name Copier
extends Machine
# Photocopieuse qui duplique N'IMPORTE QUEL objet.
signal copied(kind: String)
var zone: Zone
var button: PushButton
var beam: MeshInstance3D
var busy := false

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.4, 0.16, 0.34), Vector3(0, 0.08, 0), Color("cfd6e4"), 0.025)
	m.box(Vector3(0.34, 0.006, 0.24), Vector3(0, 0.162, -0.02), Pal.TEAL_D, 0.002)
	m.box(Vector3(0.4, 0.02, 0.2), Vector3(0, 0.02, 0.26), Pal.STEEL, 0.008, Vector3(8, 0, 0))
	m.box(Vector3(0.4, 0.26, 0.03), Vector3(0, 0.26, -0.18), Color("b9c2d6"), 0.012, Vector3(-14, 0, 0))
	add_child(m.node())
	title("COPIE TOUT", Vector3(0, 0.3, -0.172), 0.036, Pal.INK, -14)
	solid(Vector3(0.4, 0.16, 0.34), Vector3(0, 0.08, 0))
	solid(Vector3(0.4, 0.02, 0.2), Vector3(0, 0.02, 0.26))
	zone = Zone.make(self, Vector3(0, 0.23, -0.02), Vector3(0.36, 0.16, 0.28))
	button = PushButton.make(self, Vector3(0.15, 0.16, 0.135), Pal.GREEN, "", 0.024)
	button.pressed.connect(copy)
	beam = MeshKit.new().box(Vector3(0.02, 0.008, 0.24), Vector3.ZERO, Pal.WHITE, 0.0).node(false)
	beam.visible = false
	beam.position = Vector3(-0.16, 0.168, -0.02)
	add_child(beam)

func copy() -> void:
	if busy:
		return
	busy = true
	Sfx.play("copie", global_position)
	beam.visible = true
	var tw := create_tween()
	tw.tween_property(beam, "position:x", 0.16, 0.7)
	tw.tween_property(beam, "position:x", -0.16, 0.3)
	await tw.finished
	beam.visible = false
	busy = false
	var found := zone.items()
	if found.is_empty():
		var p := Items.spawn("photo", to_global(Vector3(0, 0.08, 0.22)))
		p.tags["copie"] = true
		return
	for x in found.slice(0, 3):
		var c := Items.spawn(x.kind, to_global(Vector3(randf_range(-0.05, 0.05), 0.12, 0.24)))
		c.tags = x.tags.duplicate()
		c.tags.erase("garder")
		c.tags["copie"] = true
		c.linear_velocity = global_basis * Vector3(0, 0.5, 0.25)
		copied.emit(x.kind)
