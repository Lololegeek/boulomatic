extends Node3D
# Fait croire au jeu qu'un casque envoie des mains nues, puis des manettes, et vérifie qu'on peut attraper avec les deux.
var fake := HandPose.new()
var ht := XRHandTracker.new()
var ct := XRControllerTracker.new()

func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	ht.name = "/user/hand_tracker/right"
	ht.hand = XRPositionalTracker.TRACKER_HAND_RIGHT
	XRServer.add_tracker(ht)
	ct.name = "right_hand"
	ct.type = XRServer.TRACKER_CONTROLLER
	XRServer.add_tracker(ct)
	add_child(load("res://main.gd").new())
	Game.player.get_child(Game.player.get_child_count() - 1).queue_free()
	await _wait(2.0)
	Hand.both[1].set_meta("ecran", false)
	var h: Hand = Hand.both[1]
	for mode in ["poing", "pince", "manette"]:
		var it: Item = Item.all.filter(func(x): return x.kind == "canard" and x.pin_owner != null)[0]
		var ok := true
		await _pose(mode, it.global_position + Vector3(0.0, 0.15, 0.0), 0.0)
		await _pose(mode, it.global_position, 0.0)
		ok = ok and h.held == null and h.pose.valid and h.pose.bare == (mode != "manette")
		var open_ := h.pose.grab
		await _pose(mode, it.global_position, 1.0)
		var closed_ := h.pose.grab
		var got := h.held == it
		await _pose(mode, Vector3(0, 1.4, -0.3), 1.0)
		var follow := is_instance_valid(it) and it.global_position.distance_to(h.grab_point()) < 0.12
		await _pose(mode, Vector3(0, 1.4, -0.3), 0.0)
		print("%s : ouverte %.2f, fermée %.2f, attrape %s, suit %s, lâche %s, source ok %s" % [mode, open_, closed_, got, follow, h.held == null, ok])
		await _wait(1.2)
	get_tree().quit()

func _wait(s: float) -> void:
	for i in int(s * 72):
		await get_tree().physics_frame

func _pose(mode: String, p: Vector3, close: float) -> void:
	fake.frame = Transform3D(Basis.IDENTITY, p - Vector3(-0.03, 0, -0.03))
	var bare := mode != "manette"
	ht.has_tracking_data = bare
	ht.hand_tracking_source = XRHandTracker.HAND_TRACKING_SOURCE_UNOBSTRUCTED
	if bare:
		ct.invalidate_pose("grip")
		SynthHand.fill(fake, 1, close if mode == "poing" else 0.0, close if mode == "poing" else 0.0)
		if mode == "pince":
			var j := XRHandTracker.HAND_JOINT_THUMB_TIP
			var tip := p + Vector3(-0.01, 0.0, -0.0)
			fake.joints[XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP] = tip + Vector3(0, lerpf(0.04, 0.004, close), 0)
			fake.joints[j] = tip - Vector3(0, lerpf(0.04, 0.004, close), 0)
		for i in XRHandTracker.HAND_JOINT_MAX:
			ht.set_hand_joint_transform(i, Transform3D(Basis.IDENTITY, Game.player.to_local(fake.joints[i])))
	else:
		var t := Transform3D(Basis.IDENTITY, Game.player.to_local(fake.frame.origin))
		for n in ["grip", "aim"]:
			ct.set_pose(n, t, Vector3.ZERO, Vector3.ZERO, XRPose.XR_TRACKING_CONFIDENCE_HIGH)
		ct.set_input("grip", close)
		ct.set_input("trigger", 0.0)
	await _wait(0.4)
