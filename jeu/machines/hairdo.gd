class_name Hairdo
extends Node3D
# Tignasse : des mèches qu'on tond, qu'on teint et qu'on décoiffe.
const N := 46
var spots := PackedVector3Array()
var lens := PackedFloat32Array()
var tones := PackedColorArray()
var wind := Vector3.ZERO
var mm := MultiMesh.new()
var top: SnapZone
var lip: SnapZone

func _ready() -> void:
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = MeshKit.new().capsule(0.5, 2.0, Vector3(0, 1.0, 0), Pal.WHITE, Vector3.ZERO, 8).mesh()
	mm.instance_count = N
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.custom_aabb = AABB(Vector3(-0.6, -0.3, -0.6), Vector3(1.2, 1.2, 1.2))
	add_child(n)
	for i in N:
		var y := 1.0 - 0.78 * (i + 0.5) / N
		var a := i * 2.39996
		var r := sqrt(1.0 - y * y)
		var d := Vector3(cos(a) * r, y, sin(a) * r)
		if d.z > 0.12 and d.y < 0.93:
			d = Vector3(d.x, d.y, -d.z)
		spots.append(d)
	reset(0.16, Pal.BROWN)
	top = SnapZone.make(self, Vector3(0, 0.235, 0), ["chapeau", "couronne", "canard", "gateau"], 0.22)
	lip = SnapZone.make(self, Vector3(0, -0.055, 0.315), ["moustache"], 0.16)
	add_to_group("coiffable")
	add_to_group("peignable")

func reset(length: float, c: Color) -> void:
	lens.clear()
	tones.clear()
	for i in N:
		lens.append(length * randf_range(0.8, 1.2))
		tones.append(c.lightened(randf_range(0.0, 0.15)))
	draw_hair()

func draw_hair() -> void:
	for i in N:
		var d := spots[i]
		var p := Vector3(d.x * 0.235, d.y * 0.2, d.z * 0.235)
		var dir := (d + wind).normalized()
		var x := dir.cross(Vector3(0.3, 0.2, 1.0)).normalized()
		var z := x.cross(dir)
		var l := maxf(0.004, lens[i])
		mm.set_instance_transform(i, Transform3D(Basis(x * 0.05, dir * l * 0.5, z * 0.05), p))
		mm.set_instance_color(i, tones[i].srgb_to_linear() if false else tones[i])

func _process(dt: float) -> void:
	if wind.length() > 0.01:
		wind = wind.lerp(Vector3.ZERO, dt * 1.5)
		draw_hair()

func shave(p: Vector3, r: float) -> bool:
	var cut := false
	for i in N:
		if lens[i] < 0.02:
			continue
		var d := spots[i]
		var a := to_global(Vector3(d.x * 0.235, d.y * 0.2, d.z * 0.235))
		var b := a + global_basis * d * lens[i]
		if Geometry3D.get_closest_point_to_segment(p, a, b).distance_to(p) < r:
			lens[i] = 0.012
			cut = true
			Confetti.burst(Items.root, b, 5, [tones[i], tones[i].darkened(0.2)])
	if cut:
		Sfx.play("coupe", p, 0.4, 1.5)
		draw_hair()
	return cut

func paint(c: Color, p: Vector3, dt: float) -> bool:
	var done := false
	for i in N:
		var d := spots[i]
		var a := to_global(Vector3(d.x * 0.26, d.y * 0.25, d.z * 0.26))
		if a.distance_to(p) < 0.2:
			tones[i] = tones[i].lerp(c, minf(1.0, dt * 5.0))
			done = true
	if done:
		draw_hair()
	return done

func blow(dir: Vector3, dt: float) -> void:
	wind = (wind + global_basis.inverse() * dir * dt * 6.0).limit_length(1.6)

func bald() -> float:
	var n := 0
	for l in lens:
		if l < 0.02:
			n += 1
	return float(n) / N

func colored(c: Color) -> float:
	var n := 0
	for i in N:
		var t := tones[i]
		if lens[i] < 0.02 or absf(t.r - c.r) + absf(t.g - c.g) + absf(t.b - c.b) < 0.45:
			n += 1
	return float(n) / N
