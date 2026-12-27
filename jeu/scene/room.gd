class_name Room
extends Node3D
# Décor commun : sol, plans de travail en U, guichet devant, ville en carton derrière.
const TOP := 0.92

static func make(parent: Node3D, wall: Color, floor_: Color, counter: Color, trim: Color, front := true) -> Room:
	var r := Room.new()
	parent.add_child(r)
	var m := MeshKit.new()
	m.box(Vector3(6, 0.1, 6), Vector3(0, -0.05, 0), floor_, 0.01)
	for i in 6:
		for j in 6:
			if (i + j) % 2 == 0:
				m.box(Vector3(0.98, 0.02, 0.98), Vector3(i - 2.5, -0.004, j - 2.5), floor_.lightened(0.12), 0.004)
	# murs latéraux, fond, et encadrement du guichet
	m.box(Vector3(0.12, 3.0, 4.2), Vector3(-1.75, 1.5, 0.2), wall, 0.02)
	m.box(Vector3(0.12, 3.0, 4.2), Vector3(1.75, 1.5, 0.2), wall, 0.02)
	m.box(Vector3(3.6, 3.0, 0.12), Vector3(0, 1.5, 1.9), wall.darkened(0.06), 0.02)
	m.box(Vector3(3.6, 0.5, 0.14), Vector3(0, 2.75, -1.3), trim, 0.03)
	for x in [-1.62, 1.62]:
		m.box(Vector3(0.36, 2.6, 0.14), Vector3(x, 1.3, -1.3), wall, 0.03)
	for i in 9:
		m.box(Vector3(0.4, 0.05, 0.5), Vector3(-1.6 + i * 0.4, 2.5, -1.5), trim if i % 2 == 0 else Pal.CREAM, 0.02, Vector3(24, 0, 0))
	m.box(Vector3(3.44, 0.12, 0.03), Vector3(0, 0.12, 1.82), trim, 0.01)
	var tops := MeshKit.new()     # à part, car eux projettent une ombre
	if front:
		r._counter(tops, Vector3(2.7, TOP, 0.55), Vector3(0, 0, -0.78), counter, trim)
	r._counter(tops, Vector3(0.6, TOP, 1.35), Vector3(-0.98, 0, 0.22), counter, trim)
	r._counter(tops, Vector3(0.6, TOP, 1.35), Vector3(0.98, 0, 0.22), counter, trim)
	r._city(m)
	var n := m.node(false)
	r.add_child(n)
	r.add_child(tops.node())
	r._solid(Vector3(8, 1, 8), Vector3(0, -0.5, 0))
	r._solid(Vector3(0.2, 4, 5), Vector3(-1.8, 2, 0))
	r._solid(Vector3(0.2, 4, 5), Vector3(1.8, 2, 0))
	r._solid(Vector3(4, 4, 0.2), Vector3(0, 2, 1.95))
	return r

func _counter(m: MeshKit, s: Vector3, p: Vector3, c: Color, trim: Color) -> void:
	m.box(Vector3(s.x - 0.05, s.y - 0.05, s.z - 0.05), p + Vector3(0, (s.y - 0.05) / 2, 0), c, 0.02)
	m.box(Vector3(s.x, 0.05, s.z), p + Vector3(0, s.y - 0.025, 0), Color("ecd2a6"), 0.016)
	m.box(Vector3(s.x - 0.03, 0.08, s.z - 0.03), p + Vector3(0, 0.04, 0), trim, 0.01)
	_solid(s, p + Vector3(0, s.y / 2, 0))

func _solid(s: Vector3, p: Vector3) -> void:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = s
	c.shape = x
	b.add_child(c)
	b.position = p
	add_child(b)

func _city(m: MeshKit) -> void:
	m.box(Vector3(26, 0.1, 9), Vector3(0, -0.06, -7), Color("8fcf8a"), 0.01)
	m.box(Vector3(26, 0.04, 1.6), Vector3(0, 0.0, -4.6), Color("6f7188"), 0.01)
	var tones := [Color("f6b67a"), Color("7cc7c4"), Color("f08a8a"), Color("b59be0"), Color("f5d26b")]
	for i in 13:
		var h := 2.2 + fmod(i * 1.73, 2.6)
		var x := -9.0 + i * 1.5
		m.box(Vector3(1.3, h, 1.0), Vector3(x, h / 2, -9 - (i % 3)), tones[i % 5], 0.05)
		for k in int(h / 0.7):
			m.box(Vector3(0.8, 0.26, 0.05), Vector3(x, 0.6 + k * 0.7, -8.5 - (i % 3)), Pal.CREAM, 0.02)
	for i in 5:
		var x := -5.0 + i * 2.6
		m.cyl(0.07, 0.8, Vector3(x, 0.4, -6), Pal.BROWN)
		m.sphere(0.5, Vector3(x, 1.2, -6), Color("4fa35a"), Vector3(1, 1.1, 1), 12)
	for i in 4:
		m.sphere(0.6, Vector3(-6 + i * 4, 6 + (i % 2), -11), Pal.WHITE, Vector3(1.9, 0.7, 0.6), 12)
