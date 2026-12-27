class_name Lever
extends GrabHandle
# Levier à bascule. value va de 0 (repos) à 1 (tiré vers soi).
signal flipped(on: bool)
var value := 0.0
var on := false
var springy := true
var length := 0.16
var arm: Node3D

static func make(parent: Node3D, pos: Vector3, color := Pal.RED, deg := Vector3.ZERO, spring := true, len_ := 0.16) -> Lever:
	var l := Lever.new()
	l.springy = spring
	l.length = len_
	l.transform = MeshKit.at(pos, deg)
	parent.add_child(l)
	var base := MeshKit.new().box(Vector3(0.09, 0.05, 0.11), Vector3(0, 0.0, 0), Pal.DARK, 0.012).node()
	l.add_child(base)
	l.arm = Node3D.new()
	l.add_child(l.arm)
	l.arm.add_child(MeshKit.new().cyl(0.011, len_, Vector3(0, len_ / 2, 0), Pal.GREY).sphere(0.03, Vector3(0, len_, 0), color).node())
	l._pose()
	return l

func knob() -> Vector3:
	return arm.to_global(Vector3(0, length, 0))

func drag(h: Hand, p: Vector3) -> void:
	var l := to_local(p)
	_set_value(inverse_lerp(-0.7, 1.05, atan2(l.z, maxf(0.02, l.y))))
	if on:
		h.tap()

func _set_value(v: float) -> void:
	value = clampf(v, 0.0, 1.0)
	_pose()
	if value > 0.88 and not on:
		on = true
		Sfx.play("levier", global_position)
		flipped.emit(true)
	elif value < 0.35 and on:
		on = false
		if not springy:
			Sfx.play("levier", global_position, 0.6, 0.8)
		flipped.emit(false)

func _pose() -> void:
	arm.rotation.x = lerpf(-0.7, 1.05, value)

func _process(dt: float) -> void:
	if hand == null and springy and value > 0.0:
		_set_value(value - dt * 3.0)
