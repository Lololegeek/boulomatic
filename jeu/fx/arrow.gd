class_name HintArrow
extends Node3D
# Flèche qui rebondit au-dessus de ce qu'il faut toucher, si on cale un moment.
var target: Variant
var t := 0.0
var delay := 5.0

func _ready() -> void:
	var m := MeshKit.new().cyl(0.0, 0.06, Vector3(0, 0.03, 0), Pal.YELLOW, 0.0, Vector3.ZERO, 0.045, 12).cyl(0.016, 0.06, Vector3(0, 0.085, 0), Pal.YELLOW)
	add_child(m.node(false))
	visible = false

func point(x: Variant) -> void:
	target = x
	t = 0.0

func _process(dt: float) -> void:
	t += dt
	var p = null
	if target is String and Game.player:
		var it := Items.nearest(target, Game.player.camera.global_position)
		if it and not it.holder:
			p = it.global_position + Vector3.UP * it.def.size.y / 2
	elif target is Node3D and is_instance_valid(target):
		p = target.global_position + Vector3.UP * 0.05
	visible = p != null and t > delay
	if visible:
		global_position = p + Vector3.UP * (0.07 + 0.03 * absf(sin(t * 4.0)))
		rotation.y = t * 2.0
