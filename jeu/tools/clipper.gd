extends Tool
var buzz: AudioStreamPlayer3D

func dress() -> void:
	buzz = Sfx.loop("tondeuse", item)

func _physics_process(_dt: float) -> void:
	if buzz == null:
		return
	var on := in_use()
	if on != buzz.playing:
		buzz.playing = on
	if on:
		for n in targets("coiffable", ahead(0.1), 0.6):
			if n.shave(ahead(0.09), 0.07):
				item.holder.rumble(0.5, 0.05)
