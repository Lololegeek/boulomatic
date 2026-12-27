class_name Hand
extends Node3D
# Une main du joueur : attrape, lâche, lance, appuie. Ne sait pas si elle vient d'une manette ou des caméras.

static var both: Array[Hand] = []
static var pokes := PackedVector3Array()   # points qui peuvent enfoncer un bouton
var side := 0
var pose := HandPose.new()
var frame := Transform3D.IDENTITY
var held: Object
var closed := false
var giant := false
var scripted := false                      # piloté par les tests
var grip_node: XRController3D
var aim_node: XRController3D
var body: AnimatableBody3D
var glove: Glove
var _speed: Array[Vector3] = []
var _last := Transform3D.IDENTITY
var _spin := Vector3.ZERO
var _grace := 0.0
var _touch := 0.0
var _solid := 0.0

func _init(side_: int) -> void:
	side = side_

func _ready() -> void:
	both.append(self)
	var tracker := "left_hand" if side == 0 else "right_hand"
	grip_node = _controller(tracker, "grip")
	aim_node = _controller(tracker, "aim")
	body = AnimatableBody3D.new()
	body.sync_to_physics = false
	body.collision_layer = 4
	body.collision_mask = 0
	body.top_level = true
	var c := CollisionShape3D.new()
	var s := SphereShape3D.new()
	s.radius = 0.04
	c.shape = s
	body.add_child(c)
	add_child(body)
	glove = Glove.new()
	add_child(glove)

func _exit_tree() -> void:
	both.erase(self)

func _controller(tracker: String, pose_name: String) -> XRController3D:
	var n := XRController3D.new()
	n.tracker = tracker
	n.pose = pose_name
	get_parent().add_child.call_deferred(n)
	return n

func grab_point() -> Vector3:
	var inward := 1.0 if side == 0 else -1.0
	var palm := frame * Vector3(inward * 0.03, 0, -0.03)
	if pose.bare:
		return palm.lerp((pose.tip() + pose.thumb()) / 2.0, 0.5)
	return palm

func _physics_process(dt: float) -> void:
	if not scripted:
		var origin: Node3D = get_parent()
		pose.valid = false
		if not SourceTracking.read(pose, side, origin.global_transform):
			SourceController.read(pose, side, grip_node, aim_node)
	visible = pose.valid
	if not pose.valid:
		if held:
			let_go()
		return
	frame = pose.frame
	_measure(dt)
	# La main ne bouscule les objets que lorsqu'elle est ouverte et vide.
	_solid = move_toward(_solid, 0.0 if held or closed else 1.0, dt * 4.0 if held == null else 1.0)
	body.collision_layer = 4 if _solid >= 1.0 else 0
	body.global_position = frame.origin
	glove.show_pose(pose, 1.7 if giant else 1.0)
	var was := closed
	closed = pose.grab > (0.35 if closed else 0.6)
	if closed and not was:
		_grace = 0.18
	if not closed and was:
		let_go()
	if closed and held == null and _grace > 0.0:
		_grace -= dt
		_try_grab()
	_carry(dt)
	_touch -= dt

func _measure(dt: float) -> void:
	_speed.append((frame.origin - _last.origin) / dt)
	if _speed.size() > 5:
		_speed.pop_front()
	_spin = _rotation_between(_last.basis, frame.basis) / dt
	_last = frame

static func _rotation_between(a: Basis, b: Basis) -> Vector3:
	var q := (b.orthonormalized() * a.orthonormalized().inverse()).get_rotation_quaternion()
	if q.w < 0.0:
		q = -q
	var ang := q.get_angle()
	return q.get_axis() * ang if ang > 0.0001 else Vector3.ZERO

func velocity() -> Vector3:
	var s := Vector3.ZERO
	for v in _speed:
		s += v
	return s / maxf(1.0, _speed.size())

func _try_grab() -> void:
	var p := grab_point()
	var best: Object = null
	var d := 0.085 if not giant else 0.14
	for h in GrabHandle.all:
		var k: float = h.distance_to(p)
		if h.enabled and k < d:
			d = k
			best = h
	for x in Item.all:
		if x.is_queued_for_deletion() or x.tags.has("fixe") or (x.holder and x.holder == self):
			continue
		if x.host and x.host.contents.back() != x:
			continue
		var k := x.distance_to(p) + (0.012 if x.host else 0.0)
		if k < d:
			d = k
			best = x
	if best == null:
		return
	held = best
	if best is Item:
		best.hold(self)
	else:
		best.grab(self)
	Sfx.play("prise", p, 0.5, randf_range(0.95, 1.1))
	rumble(0.5, 0.05)

func let_go() -> void:
	var h := held
	held = null
	if not is_instance_valid(h):
		return
	if h is Item:
		var arm: Vector3 = h.global_position - frame.origin
		h.release((velocity() + _spin.cross(arm) * 0.6) * 1.25, _spin)
	else:
		h.drop()

# L'objet n'est plus à nous (mangé, donné, pris par l'autre main).
func forget() -> void:
	if is_instance_valid(held) and held is Item:
		held.holder = null
		held.gravity_scale = 1.0
	held = null

func _carry(dt: float) -> void:
	if held == null:
		return
	if not is_instance_valid(held):
		held = null
		return
	if held is GrabHandle:
		held.drag(self, grab_point())
		return
	var it: Item = held
	var target := frame * it.grab_xf
	var gap := target.origin - it.global_position
	if gap.length() > 0.7:
		it.global_transform = target
		return
	it.linear_velocity = (gap / dt * 0.7).limit_length(14.0)
	it.angular_velocity = (_rotation_between(it.global_basis, target.basis) / dt * 0.6).limit_length(30.0)

func rumble(force: float, seconds: float) -> void:
	if not pose.bare and grip_node:
		grip_node.trigger_haptic_pulse("haptic", 0.0, force, seconds, 0.0)

# Petit retour quand on appuie sur quelque chose.
func tap() -> void:
	if _touch <= 0.0:
		_touch = 0.1
		rumble(0.8, 0.06)

static func refresh_pokes() -> void:
	pokes.clear()
	for h in both:
		if h.pose.valid:
			pokes.append(h.pose.tip())
			pokes.append(h.frame * Vector3(0, 0, -0.045))
