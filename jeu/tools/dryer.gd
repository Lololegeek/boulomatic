extends Tool
# Souffle sur les objets... et sur les coiffures.
var wind: AudioStreamPlayer3D

func dress() -> void:
	wind = Sfx.loop("souffle", item)

func _physics_process(dt: float) -> void:
	if wind == null:
		return
	var on := in_use()
	if on != wind.playing:
		wind.playing = on
	if not on:
		return
	var dir := -item.global_basis.z
	for n in targets("coiffable", ahead(0.3), 0.7):
		n.blow(dir, dt)
	for x in Item.all:
		if x != item and not x.freeze and x.holder == null and x.distance_to(ahead(0.3)) < 0.18:
			x.apply_central_force(dir * 2.2 * x.mass * 6.0)
