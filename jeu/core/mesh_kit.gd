class_name MeshKit
# Mini-modeleur : empile des formes arrondies colorées dans un seul maillage (donc un seul appel de rendu).

static var material: StandardMaterial3D
var verts := PackedVector3Array()
var norms := PackedVector3Array()
var cols := PackedColorArray()
var idx := PackedInt32Array()
var xf := Transform3D.IDENTITY

static func mat() -> StandardMaterial3D:
	if material == null:
		material = StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.roughness = 0.75
		material.metallic_specular = 0.25
		material.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	return material

static func at(p: Vector3, deg := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(deg * PI / 180.0), p)

func _push(v: Vector3, n: Vector3, c: Color, t: Transform3D) -> void:
	verts.append(xf * (t * v))
	norms.append((xf.basis * (t.basis * n)).normalized())
	cols.append(c)

# Pavé aux arêtes arrondies.
func box(size: Vector3, pos: Vector3, c: Color, bevel := 0.01, deg := Vector3.ZERO) -> MeshKit:
	var h := size / 2.0
	var b: float = min(bevel, min(h.x, min(h.y, h.z)) * 0.98)
	var t := at(pos, deg)
	for axis in 3:
		for s in [-1.0, 1.0]:
			var u: int = (axis + 1) % 3
			var v: int = (axis + 2) % 3
			var base := verts.size()
			for i in 4:
				for j in 4:
					var p := Vector3.ZERO
					p[axis] = s * h[axis]
					p[u] = [-h[u], -h[u] + b, h[u] - b, h[u]][i]
					p[v] = [-h[v], -h[v] + b, h[v] - b, h[v]][j]
					var inner := p.clamp(-(h - Vector3.ONE * b), h - Vector3.ONE * b)
					var n := (p - inner).normalized()
					_push(inner + n * b, n, c, t)
			for i in 3:
				for j in 3:
					var a := base + i * 4 + j
					if s > 0:
						idx.append_array([a, a + 1, a + 5, a, a + 5, a + 4])
					else:
						idx.append_array([a, a + 5, a + 1, a, a + 4, a + 5])
	return self

# Profil tourné autour de l'axe Y : points (rayon, hauteur) de bas en haut.
func lathe(profile: Array, pos: Vector3, c: Color, seg := 18, deg := Vector3.ZERO, smooth := false) -> MeshKit:
	var t := at(pos, deg)
	for k in profile.size() - 1:
		var p: Vector2 = profile[k]
		var q: Vector2 = profile[k + 1]
		var d := q - p
		if d.length() < 0.00001:
			continue
		var n0 := Vector2(d.y, -d.x).normalized()
		var n1 := n0
		if smooth:
			if k > 0:
				var e: Vector2 = p - profile[k - 1]
				n0 = (n0 + Vector2(e.y, -e.x).normalized()).normalized()
			if k < profile.size() - 2:
				var e: Vector2 = profile[k + 2] - q
				n1 = (n1 + Vector2(e.y, -e.x).normalized()).normalized()
		var base := verts.size()
		for i in seg + 1:
			var a := TAU * i / seg
			var r := Vector3(cos(a), 0, sin(a))
			_push(r * p.x + Vector3.UP * p.y, r * n0.x + Vector3.UP * n0.y, c, t)
			_push(r * q.x + Vector3.UP * q.y, r * n1.x + Vector3.UP * n1.y, c, t)
		for i in seg:
			var a := base + i * 2
			idx.append_array([a, a + 2, a + 1, a + 1, a + 2, a + 3])
	return self

# Cylindre plein à bords adoucis.
func cyl(r: float, h: float, pos: Vector3, c: Color, bevel := 0.006, deg := Vector3.ZERO, r_top := -1.0, seg := 18) -> MeshKit:
	var rt := r if r_top < 0.0 else r_top
	var b: float = min(bevel, min(h * 0.45, max(r, rt) * 0.6))
	return lathe([Vector2(0, -h / 2), Vector2(max(0.0, r - b), -h / 2), Vector2(r, -h / 2 + b), Vector2(rt, h / 2 - b), Vector2(max(0.0, rt - b), h / 2), Vector2(0, h / 2)], pos, c, seg, deg)

func sphere(r: float, pos: Vector3, c: Color, squash := Vector3.ONE, seg := 16, deg := Vector3.ZERO) -> MeshKit:
	var prof := []
	for i in 9:
		var a := -PI / 2 + PI * i / 8
		prof.append(Vector2(cos(a) * r, sin(a) * r))
	var old := xf
	xf = xf * at(pos, deg) * Transform3D(Basis.from_scale(squash), Vector3.ZERO)
	lathe(prof, Vector3.ZERO, c, seg, Vector3.ZERO, true)
	xf = old
	return self

func capsule(r: float, h: float, pos: Vector3, c: Color, deg := Vector3.ZERO, seg := 12) -> MeshKit:
	var prof := []
	var k := h / 2 - r
	for i in 5:
		var a := -PI / 2 + PI / 2 * i / 4
		prof.append(Vector2(cos(a) * r, sin(a) * r - k))
	for i in 5:
		var a := PI / 2 * i / 4
		prof.append(Vector2(cos(a) * r, sin(a) * r + k))
	return lathe(prof, pos, c, seg, deg, true)

func torus(r: float, tube: float, pos: Vector3, c: Color, deg := Vector3.ZERO, seg := 18) -> MeshKit:
	var prof := []
	for i in 9:
		var a := -PI + TAU * i / 8
		prof.append(Vector2(r + cos(a) * tube, sin(a) * tube))
	return lathe(prof, pos, c, seg, deg, true)

# Récipient creux : paroi extérieure, bord, paroi intérieure.
func bowl(r_bottom: float, r_top: float, h: float, pos: Vector3, c: Color, inside := Color(0, 0, 0, 0), wall := 0.008) -> MeshKit:
	var ic := c if inside.a == 0.0 else inside
	lathe([Vector2(0, 0), Vector2(r_bottom, 0), Vector2(r_top, h), Vector2(r_top - wall, h)], pos, c)
	lathe([Vector2(r_top - wall, h), Vector2(max(0.001, r_bottom - wall), wall), Vector2(0, wall)], pos, ic)
	return self

func mesh() -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, mat())
	return m

func node(shadow := true) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
