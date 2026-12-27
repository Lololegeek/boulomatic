extends Tool
# Bouteilles qu'on presse : sauces, huile, seringue. Touche le récipient le plus proche.
var wait := 0.0

func _physics_process(dt: float) -> void:
	wait -= dt
	if not in_use() or wait > 0.0:
		return
	var liquid: String = item.def.extra.liquide
	var color: Color = item.def.extra.couleur
	var p := item.global_position
	for n in targets("recoit", p, 0.34):
		if n.receive(liquid, dt):
			Puff.make(Items.root, n.global_position + Vector3.UP * 0.03, color, 4, 0.03, 0.2)
			_fx()
			return
	var best: Item = null
	for x in Item.all:
		if x != item and x.host == null and not x.tags.has(liquid) and not x.tags.has("fixe") and (x.def.stack != "" or x.def.food) and x.def.tool == "" and x.distance_to(p) < 0.24:
			if best == null or x.distance_to(p) < best.distance_to(p):
				best = x
	if best and best.pin_owner == null:
		best.tags[liquid] = true
		var m := MeshKit.new()
		var top := Stacker.top(best) if best.def.stack == "on" else best.def.size.y / 2
		for i in 7:
			m.capsule(0.007, 0.024, Vector3((i - 3) * best.def.size.x * 0.11, top + 0.006, sin(i * 1.6) * 0.012), color, Vector3(0, 40 * (i % 2 * 2 - 1), 90), 7)
		best.model.add_child(m.node(false))
		_fx()

func _fx() -> void:
	wait = 0.16
	Sfx.play("prout", item.global_position, 0.7, randf_range(0.8, 1.3))
	if item.holder:
		item.holder.rumble(0.4, 0.05)
