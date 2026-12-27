class_name RobotLook
# Fabrique le corps d'un robot : œuf en tôle sur une roue, yeux de grenouille sur ressorts, gants flottants.
const TONES := [Color("ff8f3a"), Color("3fb7b0"), Color("ee5f6d"), Color("8a63d2"), Color("5a8fe6"), Color("7cc254"), Color("f2b632"), Color("e07ab8")]

static func build(r: Robot) -> void:
	var c: Color = r.look.get("couleur", TONES.pick_random())
	var dark := c.darkened(0.28)
	var m := MeshKit.new()
	# roue
	m.torus(0.13, 0.065, Vector3(0, 0.2, 0), Pal.INK, Vector3(0, 0, 90))
	m.cyl(0.08, 0.1, Vector3(0, 0.2, 0), Pal.GREY, 0.01, Vector3(0, 0, 90))
	m.box(Vector3(0.05, 0.3, 0.08), Vector3(-0.12, 0.34, 0), Pal.STEEL, 0.015)
	m.box(Vector3(0.05, 0.3, 0.08), Vector3(0.12, 0.34, 0), Pal.STEEL, 0.015)
	m.box(Vector3(0.3, 0.06, 0.1), Vector3(0, 0.49, 0), Pal.STEEL, 0.02)
	# coque en œuf
	m.lathe([Vector2(0, 0.5), Vector2(0.17, 0.52), Vector2(0.26, 0.62), Vector2(0.3, 0.8), Vector2(0.295, 0.98)], Vector3.ZERO, c, 22, Vector3.ZERO, true)
	m.lathe([Vector2(0.315, 0.97), Vector2(0.325, 1.0), Vector2(0.315, 1.03)], Vector3.ZERO, Pal.CREAM, 22, Vector3.ZERO, true)
	m.lathe([Vector2(0.295, 1.02), Vector2(0.28, 1.18), Vector2(0.225, 1.32), Vector2(0.13, 1.41), Vector2(0, 1.44)], Vector3.ZERO, c, 22, Vector3.ZERO, true)
	# hublot sur le ventre, avec jauge
	m.cyl(0.1, 0.03, Vector3(0, 0.8, 0.285), Pal.CREAM, 0.01, Vector3(90, 0, 0))
	m.cyl(0.078, 0.036, Vector3(0, 0.8, 0.288), Pal.TEAL_D, 0.006, Vector3(90, 0, 0))
	m.box(Vector3(0.012, 0.06, 0.01), Vector3(0.012, 0.815, 0.309), Pal.YELLOW, 0.003, Vector3(0, 0, -35))
	# bouche : une grille en sourire
	for i in 5:
		var a := (i - 2) * 0.2
		m.box(Vector3(0.028, 0.045, 0.02), Vector3(sin(a) * 0.3, 1.105 + absf(i - 2) * 0.012, cos(a) * 0.292), dark, 0.008, Vector3(0, rad_to_deg(a), 0))
	for s in [-1, 1]:
		m.cyl(0.055, 0.05, Vector3(s * 0.31, 0.93, 0), dark, 0.012, Vector3(0, 0, 90))
		# ressorts des yeux
		for k in 4:
			m.torus(0.026, 0.007, Vector3(s * 0.1, 1.36 + k * 0.022, 0.1), Pal.GREY, Vector3.ZERO, 10)
	RobotHats.add(m, r.look.get("chapeau", ""))
	r.body.add_child(m.node())
	for s in [-1, 1]:
		var eye := Node3D.new()
		eye.position = Vector3(s * 0.1, 1.52, 0.1)
		eye.add_child(MeshKit.new().sphere(0.088, Vector3.ZERO, Pal.WHITE).lathe([Vector2(0.094, 0.02), Vector2(0.08, 0.055), Vector2(0.045, 0.085), Vector2(0, 0.096)], Vector3.ZERO, dark, 16, Vector3(-12, 0, 0), true).node(false))
		var pupil := MeshKit.new().sphere(0.04, Vector3(0, 0, 0.068), Pal.INK, Vector3(1, 1.15, 0.7), 12).sphere(0.012, Vector3(0.014, 0.018, 0.094), Pal.WHITE, Vector3.ONE, 8).node(false)
		eye.add_child(pupil)
		r.body.add_child(eye)
		r.pupils.append(pupil)
		var arm := MeshKit.new().sphere(0.07, Vector3.ZERO, Pal.CREAM, Vector3(0.9, 1, 1)).capsule(0.022, 0.09, Vector3(-s * 0.055, 0.03, 0.03), Pal.CREAM, Vector3(0, 0, s * 50)).torus(0.045, 0.016, Vector3(0, 0.065, 0), dark).node()
		arm.position = Vector3(s * 0.44, 0.98, 0.14)
		r.body.add_child(arm)
		r.arms.append(arm)
