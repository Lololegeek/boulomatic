class_name Puff
# Petit nuage : vapeur, fumée, peinture, étincelles.
static func make(parent: Node, pos: Vector3, color: Color, amount := 10, size := 0.05, up := 0.5, loop := false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.one_shot = not loop
	p.explosiveness = 0.0 if loop else 0.9
	p.lifetime = 0.8
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = up * 0.5
	p.initial_velocity_max = up
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	var c := Curve.new()
	c.add_point(Vector2(0, 0.3))
	c.add_point(Vector2(0.3, 1.0))
	c.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = c
	var s := SphereMesh.new()
	s.radius = size / 2
	s.height = size
	s.radial_segments = 8
	s.rings = 4
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.material = m
	p.mesh = s
	parent.add_child(p)
	p.global_position = pos
	p.emitting = true
	if not loop:
		p.finished.connect(p.queue_free)
	return p
