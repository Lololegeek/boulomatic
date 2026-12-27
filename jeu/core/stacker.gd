class_name Stacker
# Empile les objets posés sur une assiette, ou les range dans un sac, un cornet, un panier.

static func try_attach(x: Item) -> bool:
	if x.def.stack != "" and x.contents.size() > 0:
		return false
	var best: Item = null
	var best_d := 1.0
	for c in Item.all:
		if c == x or c.def.stack == "" or c.host or c.is_queued_for_deletion() or c.kind == x.kind or c.contents.size() >= 14:
			continue
		var l := c.global_transform.affine_inverse() * x.global_position
		var r: float = max(c.def.size.x, c.def.size.z) / 2.0 + 0.03
		var flat := Vector2(l.x, l.z).length()
		if flat < r and l.y > -c.def.size.y * 0.5 and l.y < reach_up(c, x) and flat < best_d and c.global_basis.y.y > 0.6:
			best = c
			best_d = flat
	if best == null:
		return false
	best.attach(x)
	return true

# Hauteur jusqu'où on considère que l'objet est posé dessus (ou dedans).
static func reach_up(c: Item, x: Item) -> float:
	return top(c) + 0.16 if c.def.stack != "in" else c.def.size.y / 2 + x.def.size.y / 2 + 0.08

static func top(c: Item) -> float:
	var y := 0.0 if c.def.stack == "in" else c.def.size.y / 2.0
	if c.def.stack == "on":
		for x in c.contents:
			y += x.def.size.y * 0.92
	return y

static func layout(c: Item) -> void:
	var y := c.def.size.y / 2.0
	var i := 0
	for x in c.contents:
		if c.def.stack == "on":
			var turn := x.transform.basis.get_euler().y
			x.transform = Transform3D(Basis(Vector3.UP, turn), Vector3(0, y + x.def.size.y / 2.0, 0))
			y += x.def.size.y * 0.92
		elif c.def.stack == "ring":
			var k := i * 2.1
			x.transform = Transform3D(Basis.IDENTITY, Vector3(cos(k) * 0.045, y + x.def.size.y * 0.4, sin(k) * 0.045))
		else:
			var a := i * 2.4
			var r := c.def.size.x * 0.2 if c.contents.size() > 1 else 0.0
			var lift := c.def.size.y * (0.05 + 0.1 * floorf(i / 3.0))
			x.transform = Transform3D(Basis.from_euler(Vector3(0.3 * sin(a * 3), a, 0.3)), Vector3(cos(a) * r, lift, sin(a) * r))
		i += 1
