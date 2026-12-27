class_name Cord
extends GrabHandle
# Cordon à tirer vers le bas.
signal pulled
var drop_y := 0.0
var line: Node3D
var rest := Vector3.ZERO
var _armed := true

static func make(parent: Node3D, pos: Vector3, text: String, color := Pal.RED) -> Cord:
	var c := Cord.new()
	c.reach = 0.055
	c.position = pos
	parent.add_child(c)
	c.line = Node3D.new()
	c.add_child(c.line)
	c.line.add_child(MeshKit.new().cyl(0.006, 1.4, Vector3(0, 0.74, 0), Pal.CREAM, 0.001).sphere(0.05, Vector3.ZERO, color, Vector3(1, 1.15, 1)).node())
	var l := Fonts.label(text, 0.042, Pal.WHITE, Fonts.TITLE)
	l.outline_size = 14
	l.outline_modulate = Pal.INK
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	l.position.y = 0.11
	c.line.add_child(l)
	return c

func knob() -> Vector3:
	return line.global_position

func drag(h: Hand, p: Vector3) -> void:
	drop_y = clampf(-to_local(p).y, 0.0, 0.26)
	if drop_y > 0.19 and _armed:
		_armed = false
		Sfx.play("levier", global_position, 1.0, 1.3)
		h.tap()
		pulled.emit()

func _process(dt: float) -> void:
	if hand == null:
		drop_y = move_toward(drop_y, 0.0, dt * 1.2)
		if drop_y < 0.05:
			_armed = true
	line.position.y = -drop_y
