class_name Monster
extends Node3D
# Créature à assembler : deux yeux, un cerveau, un bras, puis la foudre.
var parts: Array[SnapZone] = []
var alive := false
var torso: Node3D
var t := 0.0

func _ready() -> void:
	torso = Node3D.new()
	add_child(torso)
	var c := Pal.LIME.darkened(0.12)
	var m := MeshKit.new()
	m.box(Vector3(0.2, 0.2, 0.15), Vector3(0, 0.15, 0), c, 0.05)
	m.box(Vector3(0.17, 0.15, 0.14), Vector3(0, 0.33, 0), c, 0.045)
	m.box(Vector3(0.1, 0.012, 0.01), Vector3(0, 0.29, 0.07), Pal.INK, 0.004)
	for i in 3:
		m.box(Vector3(0.014, 0.018, 0.01), Vector3((i - 1) * 0.03, 0.3, 0.071), Pal.WHITE, 0.003)
	for s in [-1, 1]:
		m.box(Vector3(0.07, 0.07, 0.1), Vector3(s * 0.06, 0.035, 0.01), Pal.INK, 0.02)
		m.cyl(0.012, 0.04, Vector3(s * 0.1, 0.27, 0), Pal.GREY, 0.003, Vector3(0, 0, 90))
	m.capsule(0.022, 0.15, Vector3(-0.14, 0.17, 0), c, Vector3(0, 0, -30))
	m.box(Vector3(0.05, 0.004, 0.1), Vector3(0, 0.407, 0), Pal.INK, 0.001)
	torso.add_child(m.node())
	parts.append(SnapZone.make(torso, Vector3(-0.04, 0.35, 0.065), ["oeil"], 0.1))
	parts.append(SnapZone.make(torso, Vector3(0.04, 0.35, 0.065), ["oeil"], 0.1))
	parts.append(SnapZone.make(torso, Vector3(0, 0.44, 0), ["cerveau"], 0.14))
	parts.append(SnapZone.make(torso, Vector3(0.18, 0.2, 0), ["bras"], 0.15, Vector3(0, 0, 20)))

func missing() -> int:
	return parts.filter(func(z): return not is_instance_valid(z.item)).size()

func wake() -> void:
	alive = true
	for z in parts:
		if is_instance_valid(z.item):
			z.item.tags["fixe"] = true
	Confetti.burst(self, global_position + Vector3.UP * 0.4, 50)

func _process(dt: float) -> void:
	if not alive:
		return
	t += dt
	torso.position.y = absf(sin(t * 7.0)) * 0.06
	torso.rotation = Vector3(0, sin(t * 3.5) * 0.5, sin(t * 7.0) * 0.16)
