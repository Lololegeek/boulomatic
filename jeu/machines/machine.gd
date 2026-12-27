class_name Machine
extends Node3D
# Base des machines posées sur un plan de travail (origine = surface du plan).
func setup(parent: Node3D, pos: Vector3, turn := 0.0) -> void:
	position = pos
	rotation_degrees.y = turn
	parent.add_child(self)

# Boîte solide pour que les objets se posent dessus / cognent dedans.
func solid(size: Vector3, pos: Vector3) -> void:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	b.add_child(c)
	b.position = pos
	add_child(b)

func title(text: String, pos: Vector3, size := 0.035, color := Pal.WHITE, tilt := 0.0) -> Label3D:
	var l := Fonts.label(text, size, color, Fonts.TITLE)
	l.position = pos
	l.rotation_degrees.x = tilt
	add_child(l)
	return l
