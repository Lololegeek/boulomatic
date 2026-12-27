class_name SourceTracking
# Suivi des mains nues par les caméras du casque.
static func read(pose: HandPose, side: int, origin: Transform3D) -> bool:
	var t := XRServer.get_tracker("/user/hand_tracker/" + ("left" if side == 0 else "right")) as XRHandTracker
	if t == null or not t.has_tracking_data or t.hand_tracking_source == XRHandTracker.HAND_TRACKING_SOURCE_CONTROLLER:
		return false
	for i in XRHandTracker.HAND_JOINT_MAX:
		pose.joints[i] = origin * t.get_hand_joint_transform(i).origin
	from_joints(pose)
	pose.bare = true
	return true

# Déduit l'orientation et les gestes à partir des positions des articulations.
static func from_joints(pose: HandPose) -> void:
	var j := pose.joints
	var wrist := j[XRHandTracker.HAND_JOINT_WRIST]
	var knuckle := j[XRHandTracker.HAND_JOINT_MIDDLE_FINGER_PHALANX_PROXIMAL]
	var forward := (knuckle - wrist).normalized()
	var up := j[XRHandTracker.HAND_JOINT_INDEX_FINGER_PHALANX_PROXIMAL] - j[XRHandTracker.HAND_JOINT_PINKY_FINGER_PHALANX_PROXIMAL]
	up = (up - forward * up.dot(forward)).normalized()
	if forward.length() < 0.5 or up.length() < 0.5:
		return
	pose.frame = Transform3D(Basis(up.cross(-forward), up, -forward), wrist.lerp(knuckle, 0.75))
	# Poing : le bout des doigts revient vers la paume. Pince : pouce contre index.
	var fist := 0.0
	for tip in [XRHandTracker.HAND_JOINT_MIDDLE_FINGER_TIP, XRHandTracker.HAND_JOINT_RING_FINGER_TIP, XRHandTracker.HAND_JOINT_PINKY_FINGER_TIP]:
		fist += clampf(remap(j[tip].distance_to(wrist), 0.145, 0.085, 0.0, 1.0), 0.0, 1.0) / 3.0
	var pinch := clampf(remap(j[XRHandTracker.HAND_JOINT_THUMB_TIP].distance_to(j[XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP]), 0.055, 0.018, 0.0, 1.0), 0.0, 1.0)
	pose.grab = maxf(fist, pinch)
	pose.use = clampf(remap(j[XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP].distance_to(wrist), 0.15, 0.09, 0.0, 1.0), 0.0, 1.0)
	pose.valid = true
