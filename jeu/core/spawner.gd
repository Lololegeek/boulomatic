class_name Spawner
extends Node3D
# Réserve infinie : dès qu'on prend l'objet, un autre apparaît.

var kind := ""
var item: Item
var wait := 0.0
var setup_item := Callable()

static func make(parent: Node3D, kind_: String, pos: Vector3, deg := Vector3.ZERO, prepare := Callable()) -> Spawner:
	var s := Spawner.new()
	s.kind = kind_
	s.setup_item = prepare
	s.transform = MeshKit.at(pos + Vector3.UP * Items.def(kind_).size.y / 2.0, deg)
	parent.add_child(s)
	return s

func _physics_process(dt: float) -> void:
	if is_instance_valid(item) and item.pin_owner == self:
		return
	wait -= dt
	if wait > 0.0 or Items.root == null:
		return
	item = Items.spawn(kind, global_position)
	if setup_item.is_valid():
		setup_item.call(item)
	item.pin(self, global_transform)
	item.model.scale = Vector3.ONE * 0.1
	create_tween().tween_property(item.model, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func unpin(_x: Item) -> void:
	item = null
	wait = 0.9
