class_name Robot
extends Node3D
# Un client robot : entre, parle, regarde le joueur, râle quand on lui lance des trucs, prend ses commandes.

signal hit(item: Item)
var look := {}
var body: Node3D
var pupils: Array[Node3D] = []
var arms: Array[Node3D] = []
var bubble: Bubble
var t := randf() * 10.0
var talk := 0.0
var voice := 1.0
var ouch := 0.0
var walking := 0.0
var hits := 0
const OUCH := ["Aïe ! Mes boulons !", "Hé ! Je vais appeler mon syndicat !", "C'est comme ça qu'on traite la clientèle ?!", "Ma garantie ne couvre pas ça !", "Joli tir. Mais aïe."]

static func make(parent: Node3D, look_: Dictionary) -> Robot:
	var r := Robot.new()
	r.look = look_
	r.voice = look_.get("voix", randf_range(0.75, 1.4))
	parent.add_child(r)
	return r

func _ready() -> void:
	body = Node3D.new()
	add_child(body)
	RobotLook.build(self)
	bubble = Bubble.new()
	bubble.position = Vector3(0, 1.72, 0.16)
	add_child(bubble)

func enter(x := 0.0, z := -1.62) -> void:
	position = Vector3(2.9 if randf() < 0.5 else -2.9, 0, z)
	await _roll(x)

func leave() -> void:
	bubble.hide_text()
	await _roll(3.2 if randf() < 0.5 else -3.2)
	queue_free()

func _roll(x: float) -> void:
	walking = signf(x - position.x)
	Sfx.play("roule", global_position + Vector3.UP, 0.5, voice)
	var tw := create_tween()
	tw.tween_property(self, "position:x", x, absf(x - position.x) / 2.3 + 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	walking = 0.0

func say(text: String) -> void:
	bubble.show_text(text)
	talk = clampf(text.length() * 0.045, 0.5, 2.2)
	_babble()

func _babble() -> void:
	while talk > 0.0 and is_inside_tree():
		Sfx.play("bla%d" % randi_range(1, 6), global_position + Vector3.UP * 1.4, 0.55, voice * randf_range(0.88, 1.14))
		await get_tree().create_timer(randf_range(0.09, 0.15)).timeout

# Attrape un objet posé pour lui et le fait disparaître.
func take(it: Item) -> void:
	if not is_instance_valid(it):
		return
	if it.holder:
		it.holder.forget()
	it.tags["fixe"] = true
	it.pin(self, it.global_transform)
	Sfx.play("wouh", global_position + Vector3.UP * 1.3, 0.8, voice)
	var tw := create_tween()
	tw.tween_property(it, "global_position", global_position + Vector3(0, 1.25, 0.32), 0.45).set_trans(Tween.TRANS_BACK)
	tw.tween_property(it, "scale", Vector3.ONE * 0.05, 0.2)
	await tw.finished
	if is_instance_valid(it):
		it.queue_free()

func unpin(_x: Item) -> void:
	pass

func happy() -> void:
	Confetti.burst(self, global_position + Vector3(0, 1.5, 0.3), 30)
	var tw := create_tween()
	for i in 2:
		tw.tween_property(body, "position:y", 0.14, 0.14).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(body, "position:y", 0.0, 0.14).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)

func _process(dt: float) -> void:
	t += dt
	talk -= dt
	ouch -= dt
	var wob := sin(t * 2.2) * 0.02
	body.rotation.z = wob - walking * 0.16 + (sin(t * 45.0) * 0.12 if ouch > 0.0 else 0.0)
	body.scale.y = 1.0 + sin(t * 2.2) * 0.012 + (absf(sin(t * 19.0)) * 0.035 if talk > 0.0 else 0.0)
	for i in arms.size():
		arms[i].position.y = 0.98 + sin(t * 2.0 + i * 2.4) * 0.03 + (absf(sin(t * 11.0 + i)) * 0.09 if talk > 0.0 else 0.0)
	if Game.player:
		var head := Game.player.camera.global_position
		for p in pupils:
			var d: Vector3 = p.get_parent().to_local(head).normalized()
			p.position = Vector3(d.x * 0.03, clampf(d.y, -0.8, 0.8) * 0.03, 0.0)

func _physics_process(_dt: float) -> void:
	if ouch > 0.0:
		return
	for x in Item.all:
		if x.holder == null and not x.freeze and x.linear_velocity.length() > 1.8 and x.global_position.distance_to(global_position + Vector3.UP * 1.2) < 0.36:
			ouch = 1.2
			hits += 1
			x.linear_velocity = Vector3(randf_range(-0.5, 0.5), 1.2, 1.5)
			Sfx.play("boing", x.global_position)
			say(OUCH.pick_random())
			hit.emit(x)
			return
