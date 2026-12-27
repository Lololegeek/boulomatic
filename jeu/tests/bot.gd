class_name Bot
extends Node
# Main de robot : bouge à vitesse humaine, attrape et pose pour de vrai (physique comprise).
var hand: Hand
var frame := Transform3D(Basis.IDENTITY, Vector3(0.2, 1.1, -0.2))
var grab_v := 0.0
var use_v := 0.0
const SPEED := 2.2

func _ready() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	hand = Hand.both[1]
	for h in Hand.both:
		h.scripted = true
	process_physics_priority = -10

func _physics_process(_dt: float) -> void:
	if hand == null:
		return
	hand.pose.frame = frame
	hand.pose.grab = grab_v
	hand.pose.use = use_v
	SynthHand.fill(hand.pose, 1, grab_v if grab_v > 0.0 else 0.9, use_v if grab_v > 0.0 else 0.0)
	hand.pose.valid = true

func wait(s: float) -> void:
	var left := s
	while left > 0.0:
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()

func move(to: Vector3, basis_ := Basis.IDENTITY, speed := SPEED) -> void:
	var start := frame
	var n := maxi(2, int(start.origin.distance_to(to) / speed * Engine.physics_ticks_per_second))
	for i in n:
		var k := smoothstep(0.0, 1.0, float(i + 1) / n)
		frame = Transform3D(start.basis.slerp(basis_, k).orthonormalized(), start.origin.lerp(to, k))
		await get_tree().physics_frame

# Passe par le haut, comme un vrai bras.
func arc(to: Vector3, basis_ := Basis.IDENTITY) -> void:
	var y := maxf(frame.origin.y, to.y) + 0.14
	await move(Vector3(frame.origin.x, y, frame.origin.z), frame.basis, 3.0)
	await move(Vector3(to.x, y, to.z), basis_)
	await move(to, basis_, 1.4)

func palm() -> Vector3:
	return Vector3(-0.03, 0, -0.03)

func find(kind: String) -> Item:
	var c := Item.all.filter(func(x): return x.kind == kind and x.host == null and not x.tags.has("fixe") and not x.is_queued_for_deletion() and x.model.visible)
	c.sort_custom(func(a, b): return (0 if a.pin_owner is Spawner else 1) < (0 if b.pin_owner is Spawner else 1))
	return c[0] if c.size() > 0 else null

func grab(what: Variant) -> Item:
	drop()
	await wait(0.1)
	var it: Item = find(what) if what is String else what
	if it == null:
		print("    introuvable : ", what)
		return null
	await arc(it.global_position - frame.basis * palm())
	frame = Transform3D(Basis.IDENTITY, it.global_position - palm())
	await wait(0.05)
	grab_v = 1.0
	await wait(0.2)
	if not is_instance_valid(it):
		return null
	if hand.held != it:
		print("    voulait %s, a pris %s" % [it.kind, hand.held.kind if is_instance_valid(hand.held) and hand.held is Item else str(hand.held)])
	return it

func drop() -> void:
	grab_v = 0.0
	use_v = 0.0

# Déplace ce qu'on tient pour que son centre arrive à pos, puis lâche.
func put(pos: Vector3, release := true) -> void:
	if not is_instance_valid(hand.held):
		return
	var off: Vector3 = hand.held.global_position - frame.origin
	await arc(pos - off, frame.basis)
	await wait(0.25)
	if release:
		if is_instance_valid(hand.held) and hand.held.global_position.distance_to(pos) > 0.05:
			print("    dépose à ", snappedf(hand.held.global_position.distance_to(pos), 0.01), " m du but : ", hand.held.kind)
		drop()
		await wait(0.35)

func carry(what: Variant, pos: Vector3) -> Item:
	var it := await grab(what)
	await put(pos)
	return it

func poke(b: Node3D, up := Vector3.ZERO) -> void:
	drop()
	var n: Vector3 = b.global_basis.y if up == Vector3.ZERO else up
	await _poke_at(b.global_position, n)

func _poke_at(p: Vector3, n: Vector3) -> void:
	var side := Vector3.RIGHT if absf(n.x) < 0.8 else Vector3.FORWARD
	var z := n.normalized()
	var y := z.cross(side).normalized()
	var b := Basis(y.cross(z), y, z)
	var probe := HandPose.new()
	probe.frame = Transform3D(b, Vector3.ZERO)
	SynthHand.fill(probe, 1, 0.9, 0.0)
	var tip := probe.tip()
	await arc(p + n * 0.16 - tip, b)
	await move(p + n * 0.045 - tip, b, 0.6)
	await wait(0.08)
	await move(p + n * 0.16 - tip, b, 0.8)
	await move(frame.origin, Basis.IDENTITY)

func pull(l: Lever, hold := 0.15) -> void:
	drop()
	await arc(l.knob() - palm())
	grab_v = 1.0
	await wait(0.1)
	for i in 22:
		var a := lerpf(-0.7, 1.15, (i + 1) / 22.0)
		frame.origin = l.to_global(Vector3(0, cos(a), sin(a)) * l.length) - palm()
		await get_tree().physics_frame
	await wait(hold)
	drop()
	await wait(0.1)

func push(l: Lever) -> void:
	drop()
	await arc(l.knob() - palm())
	grab_v = 1.0
	await wait(0.1)
	for i in 22:
		var a := lerpf(1.05, -0.75, (i + 1) / 22.0)
		frame.origin = l.to_global(Vector3(0, cos(a), sin(a)) * l.length) - palm()
		await get_tree().physics_frame
	drop()
	await wait(0.1)

func tug(c: Cord) -> void:
	drop()
	await arc(c.knob() - palm())
	grab_v = 1.0
	await wait(0.1)
	await move(frame.origin + Vector3.DOWN * 0.25, frame.basis, 0.8)
	drop()

# Tient un outil dont l'avant est -Z et amène un point devant lui sur la cible.
func aim(target: Vector3, ahead: float, dir := Vector3.FORWARD, up_shift := 0.0) -> void:
	var it: Item = hand.held
	var g: Transform3D = it.grab_xf
	var z := -dir.normalized()
	var x := Vector3.UP.cross(z).normalized()
	if x.length() < 0.5:
		x = Vector3.RIGHT
	var want := Basis(x, z.cross(x), z)
	var fb := want * g.basis.inverse()
	var item_pos := target + z * ahead - want.y * up_shift
	await move(item_pos - fb * g.origin, fb, 1.8)
	await wait(0.06)

func throw_at(p: Vector3) -> void:
	var from := Vector3(0.15, 1.35, -0.2)
	await arc(from + Vector3(0, 0, 0.2), frame.basis)
	var d := p - from
	var t := 0.42
	var v := (d + Vector3.UP * 4.9 * t * t) / t / 1.25
	for i in 9:
		frame.origin += v / Engine.physics_ticks_per_second
		await get_tree().physics_frame
	drop()
	await wait(0.9)
