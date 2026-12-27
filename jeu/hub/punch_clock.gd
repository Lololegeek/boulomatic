class_name PunchClock
extends Machine
# La pointeuse : carte + levier = au travail.
var slot: SnapZone
var lever: Lever
var hand_: Node3D

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.36, 0.46, 0.2), Vector3(0, 0.23, -0.06), Pal.RED, 0.05)
	m.cyl(0.115, 0.03, Vector3(0, 0.33, 0.04), Pal.CREAM, 0.01, Vector3(90, 0, 0))
	for i in 12:
		m.box(Vector3(0.008, 0.02, 0.006), Vector3(sin(i * PI / 6) * 0.095, 0.33 + cos(i * PI / 6) * 0.095, 0.056), Pal.INK, 0.002, Vector3(0, 0, -i * 30))
	m.box(Vector3(0.24, 0.05, 0.16), Vector3(0, 0.1, 0.08), Pal.INK, 0.015)
	m.box(Vector3(0.16, 0.012, 0.14), Vector3(0, 0.127, 0.09), Pal.YELLOW, 0.004)
	add_child(m.node())
	hand_ = Node3D.new()
	hand_.position = Vector3(0, 0.33, 0.06)
	hand_.add_child(MeshKit.new().box(Vector3(0.01, 0.075, 0.006), Vector3(0, 0.035, 0), Pal.RED, 0.003).node(false))
	add_child(hand_)
	solid(Vector3(0.36, 0.46, 0.2), Vector3(0, 0.23, -0.06))
	slot = SnapZone.make(self, Vector3(0, 0.142, 0.1), ["carte"], 0.2)
	lever = Lever.make(self, Vector3(0.24, 0.05, 0.02), Pal.RED, Vector3.ZERO, true, 0.2)
	lever.flipped.connect(_go)

func _process(dt: float) -> void:
	hand_.rotation.z -= dt * (6.0 if is_instance_valid(slot.item) else 0.6)

func _go(on: bool) -> void:
	if not on:
		return
	if not is_instance_valid(slot.item):
		Sfx.play("non", global_position)
		return
	Sfx.play("tampon", global_position)
	Sfx.play("cloche", global_position)
	Game.go_job(slot.item.tags.metier)
