class_name Confetti
# Une bonne grosse pluie de papiers.
static func burst(parent: Node, pos: Vector3, amount := 60, colors := [Pal.RED, Pal.YELLOW, Pal.TEAL, Pal.PURPLE, Pal.LIME]) -> void:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = 1.8
	p.direction = Vector3.UP
	p.spread = 60.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 3.6
	p.angular_velocity_min = -400
	p.angular_velocity_max = 400
	p.gravity = Vector3(0, -4.5, 0)
	p.damping_min = 0.5
	p.damping_max = 1.2
	var q := BoxMesh.new()
	q.size = Vector3(0.022, 0.003, 0.03)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.material = m
	p.mesh = q
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	g.offsets = PackedFloat32Array(range(colors.size()).map(func(i): return float(i) / colors.size()))
	g.colors = PackedColorArray(colors)
	p.color_initial_ramp = g
	parent.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.finished.connect(p.queue_free)
