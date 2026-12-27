class_name Phone
extends Machine
# Téléphone à combiné : décroche et porte-le à l'oreille.
signal answered
var cradle: SnapZone
var handset: Item
var ringing := false
var wait := 0.0
var _done := false

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.2, 0.05, 0.17), Vector3(0, 0.025, 0), Pal.RED.darkened(0.12), 0.02)
	for i in 9:
		m.box(Vector3(0.022, 0.012, 0.018), Vector3((i % 3 - 1) * 0.03, 0.053, 0.005 + floorf(i / 3.0) * 0.025), Pal.CREAM, 0.004)
	add_child(m.node())
	solid(Vector3(0.2, 0.05, 0.17), Vector3(0, 0.025, 0))
	cradle = SnapZone.make(self, Vector3(0, 0.085, -0.045), ["combine"], 0.16)
	_restock()

func _restock() -> void:
	if Items.root == null:
		return
	handset = Items.spawn("combine", cradle.global_position)
	handset.tags["garder"] = true
	cradle.put(handset)

func ring() -> void:
	ringing = true
	_done = false

func _physics_process(dt: float) -> void:
	if not is_instance_valid(handset):
		_restock()
		return
	wait -= dt
	if ringing and wait < 0.0:
		wait = 1.6
		Sfx.play("telephone", global_position)
	if ringing and handset.holder and handset.global_position.distance_to(Game.player.camera.global_position) < 0.24:
		ringing = false
		Sfx.play("bla3", handset.global_position, 1.0, 1.3)
		answered.emit()
	if handset.global_position.y < 0.3 and handset.holder == null:
		cradle.put(handset)
