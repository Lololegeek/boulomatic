class_name RobotHats
# Accessoires pour reconnaître les personnages.
static func add(m: MeshKit, id: String) -> void:
	match id:
		"patron":
			m.box(Vector3(0.07, 0.17, 0.02), Vector3(0, 0.95, 0.318), Pal.RED, 0.01, Vector3(-4, 0, 0))
			m.box(Vector3(0.05, 0.045, 0.03), Vector3(0, 1.045, 0.318), Pal.RED.darkened(0.2), 0.01)
			for s in [-1, 1]:
				m.capsule(0.018, 0.11, Vector3(s * 0.045, 1.2, 0.272), Pal.INK, Vector3(0, 0, 90 + s * 18))
		"mamie":
			m.sphere(0.12, Vector3(0, 1.5, -0.08), Color("e8e2f2"))
			m.sphere(0.07, Vector3(0, 1.62, -0.1), Color("d9d0ea"))
			for i in 9:
				var a := (i - 4) * 0.28
				m.sphere(0.022, Vector3(sin(a) * 0.32, 0.99 - cos(a) * 0.03, cos(a) * 0.32), Pal.WHITE, Vector3.ONE, 8)
		"critique":
			m.cyl(0.17, 0.03, Vector3(0, 1.62, -0.04), Pal.INK, 0.01)
			m.cyl(0.11, 0.2, Vector3(0, 1.73, -0.04), Pal.INK, 0.012)
			m.cyl(0.113, 0.04, Vector3(0, 1.66, -0.04), Pal.PURPLE, 0.004)
		"gamin":
			m.sphere(0.13, Vector3(0, 1.43, -0.03), Pal.BLUE, Vector3(1.1, 0.8, 1.1))
			m.box(Vector3(0.15, 0.015, 0.12), Vector3(0, 1.45, -0.18), Pal.RED, 0.007)
			m.cyl(0.006, 0.1, Vector3(0, 1.57, -0.03), Pal.GREY, 0.001)
			m.box(Vector3(0.2, 0.01, 0.03), Vector3(0, 1.62, -0.03), Pal.YELLOW, 0.004, Vector3(0, 30, 0))
		"policier":
			m.cyl(0.16, 0.05, Vector3(0, 1.63, -0.02), Color("27406f"), 0.01)
			m.cyl(0.15, 0.07, Vector3(0, 1.68, -0.02), Color("345394"), 0.02, Vector3.ZERO, 0.2)
			m.cyl(0.03, 0.02, Vector3(0, 1.67, 0.16), Pal.YELLOW, 0.005, Vector3(80, 0, 0), -1, 6)
		"voleur":
			m.lathe([Vector2(0.302, 1.06), Vector2(0.298, 1.2)], Vector3.ZERO, Pal.INK, 22)
			m.sphere(0.2, Vector3(0, 1.38, -0.02), Pal.INK, Vector3(1.05, 0.5, 1.05))
		"rockeur":
			for i in 6:
				m.cyl(0.03, 0.2 - absf(i - 2.0) * 0.02, Vector3(0, 1.52 + 0.03 * sin(i * 0.6), 0.02 - i * 0.055), [Pal.PINK, Pal.LIME][i % 2], 0.0, Vector3(-i * 9, 0, 0), 0.002, 8)
		"chantier":
			m.lathe([Vector2(0.21, 1.6), Vector2(0.17, 1.61), Vector2(0.16, 1.68), Vector2(0.1, 1.75), Vector2(0, 1.77)], Vector3(0, 0, -0.03), Pal.YELLOW, 18, Vector3.ZERO, true)
		"docteur":
			m.torus(0.14, 0.01, Vector3(0, 1.05, 0.2), Pal.INK, Vector3(70, 0, 0))
			m.cyl(0.03, 0.015, Vector3(0, 0.92, 0.33), Pal.GREY, 0.004, Vector3(90, 0, 0))
			m.cyl(0.045, 0.01, Vector3(0, 1.46, 0.02), Pal.WHITE, 0.003, Vector3(60, 0, 0))
		"star":
			m.sphere(0.24, Vector3(0, 1.4, -0.06), Color("ffd84a"), Vector3(1.05, 0.75, 1))
			for s in [-1, 1]:
				m.sphere(0.13, Vector3(s * 0.22, 1.24, -0.08), Color("ffd84a"), Vector3(0.7, 1.4, 0.8))
		"noeud":
			for s in [-1, 1]:
				m.sphere(0.05, Vector3(s * 0.05, 1.045, 0.32), Pal.PURPLE, Vector3(1.2, 0.8, 0.5), 10)
			m.sphere(0.022, Vector3(0, 1.045, 0.335), Pal.YELLOW, Vector3.ONE, 8)
