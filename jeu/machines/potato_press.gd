class_name PotatoPress
extends Machine
# On cale une patate, on tire le levier : frites !
var slot: SnapZone
var lever: Lever

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.18, 0.03, 0.26), Vector3(0, 0.015, 0), Pal.STEEL, 0.01)
	m.box(Vector3(0.14, 0.13, 0.03), Vector3(0, 0.09, 0.04), Pal.GREY, 0.01)
	for i in 4:
		m.box(Vector3(0.006, 0.09, 0.036), Vector3((i - 1.5) * 0.026, 0.09, 0.04), Pal.INK, 0.001)
		m.box(Vector3(0.1, 0.006, 0.036), Vector3(0, 0.055 + i * 0.024, 0.04), Pal.INK, 0.001)
	add_child(m.node())
	solid(Vector3(0.18, 0.03, 0.26), Vector3(0, 0.015, 0))
	slot = SnapZone.make(self, Vector3(0, 0.08, -0.05), ["patate"], 0.12)
	lever = Lever.make(self, Vector3(0.13, 0.03, -0.04), Pal.ORANGE)
	lever.flipped.connect(_crush)

func _crush(on: bool) -> void:
	if not on or not is_instance_valid(slot.item):
		return
	var x := slot.take()
	x.queue_free()
	Sfx.play("coupe", global_position)
	Sfx.play("prout", global_position, 0.6, 0.7)
	var f := Items.spawn("frites", to_global(Vector3(0, 0.1, 0.13)))
	f.linear_velocity = global_basis * Vector3(0, 0.8, 0.5)
