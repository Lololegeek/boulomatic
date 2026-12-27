class_name Glove
extends Node3D
# Gants de ménage jaunes : 20 os dessinés en un seul appel.
const LINKS := [[1, 2], [2, 3], [3, 4], [4, 5], [1, 7], [7, 8], [8, 9], [9, 10], [1, 12], [12, 13], [13, 14], [14, 15], [1, 17], [17, 18], [18, 19], [19, 20], [1, 22], [22, 23], [23, 24], [24, 25]]
var mm := MultiMesh.new()
var cuff: MeshInstance3D

func _ready() -> void:
	top_level = true
	var bone := MeshKit.new().capsule(0.5, 2.0, Vector3.ZERO, Color("ffd84a"), Vector3.ZERO, 10).mesh()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bone
	mm.instance_count = LINKS.size() + 1
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	add_child(n)
	cuff = MeshKit.new().torus(0.032, 0.013, Vector3.ZERO, Color("ffb21f"), Vector3(90, 0, 0)).node()
	add_child(cuff)

func show_pose(pose: HandPose, zoom: float) -> void:
	global_transform = Transform3D.IDENTITY
	var j := pose.joints
	var o := pose.frame.origin
	for i in LINKS.size():
		var a: Vector3 = o + (j[LINKS[i][0]] - o) * zoom
		var b: Vector3 = o + (j[LINKS[i][1]] - o) * zoom
		var root: bool = LINKS[i][0] == 1
		mm.set_instance_transform(i, _bone(a, b, (0.03 if root else 0.021) * zoom))
	var f := pose.frame
	mm.set_instance_transform(LINKS.size(), Transform3D(f.basis * Basis.from_scale(Vector3(0.034, 0.04, 0.075) * zoom), f * Vector3(0, 0, -0.005)))
	cuff.global_transform = Transform3D(f.basis.scaled(Vector3.ONE * zoom), o + (j[1] - o) * zoom * 1.25)

static func _bone(a: Vector3, b: Vector3, width: float) -> Transform3D:
	var y := b - a
	var l := y.length()
	if l < 0.0005:
		return Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), a)
	y /= l
	var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.UP).normalized()
	var z := x.cross(y)
	return Transform3D(Basis(x * width, y * (l + width) / 2.0, z * width), (a + b) / 2.0)
