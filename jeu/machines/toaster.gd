class_name Toaster
extends Machine
# Le grille-pain qui catapulte.
var slots: Array[SnapZone] = []
var lever: Lever
var left := 0.0

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.2, 0.13, 0.15), Vector3(0, 0.07, 0), Pal.TEAL, 0.035)
	for s in [-1, 1]:
		m.box(Vector3(0.13, 0.012, 0.03), Vector3(0, 0.133, s * 0.033), Pal.INK, 0.004)
		slots.append(SnapZone.make(self, Vector3(0, 0.14, s * 0.033), ["pain"], 0.1, Vector3(90, 0, 0)))
	add_child(m.node())
	solid(Vector3(0.2, 0.11, 0.15), Vector3(0, 0.055, 0))
	lever = Lever.make(self, Vector3(0.14, 0.05, 0), Pal.RED, Vector3.ZERO, true, 0.1)
	lever.flipped.connect(_start)

func _start(on: bool) -> void:
	if on and left <= 0.0:
		left = 3.0

func _physics_process(dt: float) -> void:
	if left <= 0.0:
		return
	left -= dt
	for z in slots:
		if is_instance_valid(z.item):
			z.item.add_heat(dt / 2.8)
	if left <= 0.0:
		Sfx.play("ding", global_position)
		Sfx.play("boing", global_position)
		for z in slots:
			var x := z.take()
			if is_instance_valid(x):
				x.global_position += Vector3.UP * 0.05
				x.linear_velocity = Vector3(randf_range(-0.2, 0.2), 2.6, 0.45)
