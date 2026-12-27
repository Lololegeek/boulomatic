extends Node
# Sans casque : souris pour regarder, clic pour attraper, molette pour avancer la main. Pratique pour essayer sur PC.
var yaw := 0.0
var pitch := -0.35
var reach := 0.55
var click := false

func _input(e: InputEvent) -> void:
	if Hand.both.size() > 1 and Hand.both[1].scripted:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x * 0.003
		pitch = clampf(pitch - e.relative.y * 0.003, -1.4, 1.2)
	elif e is InputEventMouseButton:
		if e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif e.button_index == MOUSE_BUTTON_LEFT:
			click = e.pressed
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
			reach = minf(reach + 0.05, 1.1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			reach = maxf(reach - 0.05, 0.12)
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(_dt: float) -> void:
	var h: Hand = Hand.both[1] if Hand.both.size() > 1 else null
	if h == null or h.scripted:
		return
	var cam := Game.player.camera
	cam.rotation = Vector3(pitch, yaw, 0)
	h.pose.frame = Transform3D(cam.global_basis, cam.global_transform * Vector3(0.05, -0.05, -reach))
	h.pose.grab = 1.0 if click else 0.0
	h.pose.use = h.pose.grab
	SynthHand.fill(h.pose, 1, h.pose.grab, h.pose.grab)
	h.pose.valid = true
	h.set_meta("ecran", true)
