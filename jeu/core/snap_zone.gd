class_name SnapZone
extends Node3D
# Emplacement aimanté : une roue, une pile, une carte vient s'y clipser.

signal filled(item: Item)
signal emptied(item: Item)
static var all: Array[SnapZone] = []
var kinds: Array = []        # vide = tout est accepté
var radius := 0.14
var item: Item
var enabled := true

static func make(parent: Node3D, pos: Vector3, accept: Array, r := 0.14, deg := Vector3.ZERO) -> SnapZone:
	var z := SnapZone.new()
	z.kinds = accept
	z.radius = r
	z.transform = MeshKit.at(pos, deg)
	parent.add_child(z)
	return z

func _enter_tree() -> void:
	all.append(self)

func _exit_tree() -> void:
	all.erase(self)

func _process(_dt: float) -> void:
	if is_instance_valid(item) and item.pin_owner == self:
		item.global_transform = global_transform

static func try_snap(x: Item) -> bool:
	var best: SnapZone = null
	var d := 9.0
	for z in all:
		if not z.enabled or is_instance_valid(z.item) or (z.kinds.size() > 0 and not z.kinds.has(x.kind)):
			continue
		var k := z.global_position.distance_to(x.global_position)
		if k < z.radius and k < d:
			best = z
			d = k
	if best == null:
		return false
	best.put(x)
	return true

func put(x: Item) -> void:
	item = x
	x.pin(self, global_transform)
	Sfx.play("clac", global_position)
	filled.emit(x)

func unpin(x: Item) -> void:
	item = null
	emptied.emit(x)

func take() -> Item:
	var x := item
	if is_instance_valid(x):
		x.pin_owner = null
		x.unfreeze()
	item = null
	return x
