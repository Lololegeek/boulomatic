class_name Zone
extends Node3D
# Boîte invisible qui sait quels objets sont dedans.
var size := Vector3.ONE * 0.2

static func make(parent: Node3D, pos: Vector3, size_: Vector3) -> Zone:
	var z := Zone.new()
	z.size = size_
	z.position = pos
	parent.add_child(z)
	return z

func inside(p: Vector3) -> bool:
	var l := to_local(p).abs()
	return l.x < size.x / 2 and l.y < size.y / 2 and l.z < size.z / 2

func items(include_held := false) -> Array[Item]:
	var out: Array[Item] = []
	for x in Item.all:
		if (include_held or x.holder == null) and x.host == null and not x.is_queued_for_deletion() and inside(x.global_position):
			out.append(x)
	return out
