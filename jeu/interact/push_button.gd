class_name PushButton
extends Node3D
# Gros bouton qu'on enfonce avec le doigt ou la paume.
signal pressed
const TRAVEL := 0.028
var radius := 0.04
var count := 0
var toggle := false
var on := false
var enabled := true
var cap: MeshInstance3D
var _down := false
var _depth := 0.0
var _mat: StandardMaterial3D

static func make(parent: Node3D, pos: Vector3, color: Color, text := "", r := 0.04, deg := Vector3.ZERO, toggle_ := false) -> PushButton:
	var b := PushButton.new()
	b.radius = r
	b.toggle = toggle_
	b.transform = MeshKit.at(pos, deg)
	parent.add_child(b)
	b.add_child(MeshKit.new().cyl(r * 1.28, 0.02, Vector3(0, 0.01, 0), Pal.DARK, 0.006).node(false))
	b.cap = MeshKit.new().cyl(r, 0.045, Vector3.ZERO, Pal.WHITE, 0.012).node(false)
	b._mat = MeshKit.mat().duplicate()
	b._mat.albedo_color = color
	b.cap.material_override = b._mat
	b.add_child(b.cap)
	if text != "":
		var l := Fonts.label(text, minf(0.04, r * 1.8 / maxf(2.2, text.length() * 0.52)), Pal.WHITE, Fonts.TITLE)
		l.rotation_degrees.x = -90
		l.position.y = 0.0232
		b.cap.add_child(l)
	b._place()
	return b

func _place() -> void:
	cap.position.y = 0.026 + TRAVEL * (1.0 - _depth)

func _physics_process(_dt: float) -> void:
	var want := 0.45 if toggle and on else 0.0
	if enabled:
		for p in Hand.pokes:
			var l := to_local(p)
			if Vector2(l.x, l.z).length() < radius + 0.012 and l.y > -0.03 and l.y < 0.086:
				want = maxf(want, clampf((0.086 - l.y) / TRAVEL, 0.0, 1.0))
	_depth = want if want > _depth else move_toward(_depth, want, 0.12)
	_place()
	if _depth > 0.75 and not _down:
		_down = true
		press()
	elif _depth < 0.5:
		_down = false

func press() -> void:
	count += 1
	if toggle:
		on = not on
		_mat.emission_enabled = on
		_mat.emission = _mat.albedo_color * 0.5
	Sfx.play("clic", global_position, 1.0, 1.15 if on or not toggle else 0.9)
	for h in Hand.both:
		if h.pose.valid and h.pose.tip().distance_to(global_position) < 0.15:
			h.tap()
	pressed.emit()
