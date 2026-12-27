extends Tool
# Coupe ce qui passe sous la lame.
var wait := 0.0

func _physics_process(dt: float) -> void:
	wait -= dt
	if item.holder == null or wait > 0.0:
		return
	var a := ahead(0.02)
	var b := ahead(0.13)
	for x: Item in Item.all.duplicate():
		if x == item or x.def.cut == "" or x.is_queued_for_deletion():
			continue
		if minf(x.distance_to(a), minf(x.distance_to(b), x.distance_to((a + b) / 2))) < 0.02:
			wait = 0.25
			var p := x.global_position
			Sfx.play("coupe", p)
			item.holder.rumble(0.7, 0.08)
			for i in x.def.pieces:
				var n := Items.spawn(x.def.cut, p + Vector3((i - 1) * 0.055, 0.02 + i * 0.012, 0))
				n.linear_velocity = Vector3((i - 1) * 0.25, 0.4, 0)
			if x.holder:
				x.holder.forget()
			if x.pin_owner:
				x.pin_owner.call("unpin", x)
			x.queue_free()
			return
