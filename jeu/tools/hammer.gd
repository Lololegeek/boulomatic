extends Tool
# Marteau à réflexes : tape sur les genoux (et le reste).
var wait := 0.0

func _physics_process(dt: float) -> void:
	wait -= dt
	if item.holder == null or wait > 0.0 or item.linear_velocity.length() < 0.5:
		return
	for n in targets("tapable", ahead(0.095), 0.12):
		wait = 0.45
		n.whack()
		item.holder.rumble(1.0, 0.1)
		return
