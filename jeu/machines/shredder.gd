class_name Shredder
extends Machine
# Broyeur : avale tout ce qui touche la fente.
signal shredded(kind: String)
var zone: Zone
var count := {}
var teeth: MeshInstance3D
var spin := 0.0

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.26, 0.2, 0.2), Vector3(0, 0.1, 0), Pal.DARK, 0.02)
	m.box(Vector3(0.22, 0.012, 0.09), Vector3(0, 0.2, 0), Pal.INK, 0.004)
	m.box(Vector3(0.18, 0.05, 0.01), Vector3(0, 0.11, 0.1), Pal.YELLOW, 0.006)
	add_child(m.node())
	title("BROYEUR", Vector3(0, 0.11, 0.107), 0.03, Pal.INK)
	solid(Vector3(0.26, 0.19, 0.2), Vector3(0, 0.095, 0))
	teeth = MeshKit.new().cyl(0.018, 0.2, Vector3.ZERO, Pal.GREY, 0.002, Vector3(0, 0, 90), -1, 6).node(false)
	teeth.position = Vector3(0, 0.205, 0)
	add_child(teeth)
	zone = Zone.make(self, Vector3(0, 0.24, 0), Vector3(0.24, 0.12, 0.14))

func _physics_process(dt: float) -> void:
	spin = maxf(0.0, spin - dt)
	teeth.rotate_object_local(Vector3.RIGHT, dt * (2.0 + spin * 30.0))
	for x in zone.items(true):
		if x.holder and x.global_position.y > zone.global_position.y + 0.03:
			continue
		if x.pin_owner or x.tags.has("garder"):
			continue
		if x.holder:
			x.holder.forget()
		spin = 0.8
		count[x.kind] = int(count.get(x.kind, 0)) + 1
		Sfx.play("broyeur", global_position)
		Confetti.burst(self, global_position + Vector3.UP * 0.22, 26, [Pal.WHITE, Pal.CREAM, Pal.GREY])
		x.queue_free()
		shredded.emit(x.kind)
