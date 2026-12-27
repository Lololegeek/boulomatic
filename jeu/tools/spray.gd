extends Tool
# Bombe de peinture : repeint à peu près tout.
var cloud: CPUParticles3D
var hiss: AudioStreamPlayer3D

func dress() -> void:
	cloud = Puff.make(item, item.global_position, item.def.extra.couleur, 14, 0.035, 0.1, true)
	cloud.position = Vector3(0, 0.075, -0.02)
	cloud.direction = Vector3(0, 0, -1)
	cloud.spread = 14.0
	cloud.initial_velocity_min = 0.9
	cloud.initial_velocity_max = 1.3
	cloud.lifetime = 0.35
	cloud.emitting = false
	hiss = Sfx.loop("spray", item)

func _physics_process(dt: float) -> void:
	if hiss == null:
		return
	var on := in_use()
	cloud.emitting = on
	if on != hiss.playing:
		hiss.playing = on
	if not on:
		return
	var color: Color = item.def.extra.couleur
	for d in [0.12, 0.24, 0.36]:
		var p: Vector3 = ahead(d) + item.global_basis.y * 0.07
		for n in targets("peignable", p, 1.5):
			if n.paint(color, p, dt):
				return
		for x in Item.all:
			if x != item and x.def.tool == "" and x.distance_to(p) < 0.05 and x.kind != "carte":
				x.recolor(x.tint.lerp(color.lightened(0.15), minf(1.0, dt * 5.0)))
				x.tags["peint"] = item.kind
				return
