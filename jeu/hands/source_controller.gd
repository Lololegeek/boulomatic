class_name SourceController
# Manettes : position réelle, doigts animés d'après les gâchettes.

static func read(pose: HandPose, side: int, grip: XRController3D, aim: XRController3D) -> bool:
	if not grip.get_has_tracking_data():
		return false
	var trigger := grip.get_float("trigger")
	var squeeze := grip.get_float("grip")
	pose.frame = Transform3D(aim.global_basis.orthonormalized(), grip.global_position)
	pose.grab = maxf(squeeze, trigger * 0.95)
	pose.use = trigger if squeeze > 0.4 else 0.0
	pose.bare = false
	pose.valid = true
	SynthHand.fill(pose, side, squeeze, trigger, grip.is_button_touched("primary_touch") if grip.has_method("is_button_touched") else false)
	return true
