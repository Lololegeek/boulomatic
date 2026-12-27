class_name Items
# Catalogue et fabrique d'objets.

static var root: Node3D
static var _defs := {}
static var _meshes := {}

static func def(kind: String) -> ItemDef:
	if not _defs.has(kind):
		var d: ItemDef = load("res://items/%s/%s.gd" % [ItemIndex.WHERE[kind], kind]).new()
		d.kind = kind
		_defs[kind] = d
		var m := MeshKit.new()
		d.build(m)
		_meshes[kind] = m.mesh()
	return _defs[kind]

static func spawn(kind: String, pos: Vector3, deg := Vector3.ZERO) -> Item:
	var d := def(kind)
	var it := Item.new()
	it.setup(d, _meshes[kind])
	it.transform = MeshKit.at(root.to_local(pos) if root.is_inside_tree() else pos, deg)
	root.add_child(it)
	it.home = pos
	return it

# Remplace un objet par un autre au même endroit.
static func swap(it: Item, kind: String) -> Item:
	var hand := it.holder
	if hand:
		hand.forget()
	var n := spawn(kind, it.global_position)
	n.rotation.y = it.rotation.y
	it.queue_free()
	return n

static func nearest(kind: String, from: Vector3) -> Item:
	var best: Item = null
	for x in Item.all:
		if x.kind == kind and not x.is_queued_for_deletion() and (best == null or x.global_position.distance_to(from) < best.global_position.distance_to(from)):
			best = x
	return best

# Ménage : trop de bazar par terre fait ramer le casque.
static func tidy(limit := 42) -> void:
	var loose := Item.all.filter(func(x): return not x.holder and not x.pin_owner and not x.host and not x.tags.has("garder"))
	if loose.size() <= limit:
		return
	loose.sort_custom(func(a, b): return a.age > b.age)
	loose[0].queue_free()
