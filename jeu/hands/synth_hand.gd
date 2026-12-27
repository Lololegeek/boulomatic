class_name SynthHand
# Invente des doigts crédibles quand on tient une manette.
const BASE := [Vector3(0, 0.032, -0.05), Vector3(0, 0.01, -0.055), Vector3(0, -0.012, -0.05), Vector3(0, -0.032, -0.042)]
const LEN := [[0.042, 0.028, 0.024], [0.046, 0.031, 0.025], [0.042, 0.029, 0.024], [0.034, 0.023, 0.021]]

static func fill(pose: HandPose, side: int, squeeze: float, trigger: float, _thumb := false) -> void:
	var inward := 1.0 if side == 0 else -1.0   # direction de la paume sur X
	var f := pose.frame
	pose.joints[XRHandTracker.HAND_JOINT_PALM] = f.origin
	pose.joints[XRHandTracker.HAND_JOINT_WRIST] = f * Vector3(0, 0, 0.045)
	for i in 4:
		var curl := lerpf(0.12, 1.45, trigger if i == 0 else squeeze)
		var first: int = XRHandTracker.HAND_JOINT_INDEX_FINGER_METACARPAL + i * 5
		var p: Vector3 = BASE[i]
		pose.joints[first] = f * Vector3(0, p.y * 0.6, 0.015)
		pose.joints[first + 1] = f * p
		var a := 0.0
		for k in 3:
			a += curl * [0.85, 1.05, 0.8][k]
			p += Vector3(inward * sin(a), 0, -cos(a)) * LEN[i][k]
			pose.joints[first + 2 + k] = f * p
	var close := maxf(squeeze, trigger)
	var t := Vector3(inward * 0.012, 0.03, 0.02)
	pose.joints[XRHandTracker.HAND_JOINT_THUMB_METACARPAL] = f * t
	for k in 3:
		t += Vector3(inward * lerpf(0.35, 0.8, close), lerpf(0.75, 0.1, close), -0.75).normalized() * [0.032, 0.028, 0.022][k]
		pose.joints[XRHandTracker.HAND_JOINT_THUMB_PHALANX_PROXIMAL + k] = f * t
