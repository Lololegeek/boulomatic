class_name Basket
extends Machine
# Corbeille : on y lance, ça compte les paniers.
signal scored(total: int)
var zone: Zone
var total := 0
var sign_: Label3D

func _ready() -> void:
	var m := MeshKit.new().bowl(0.09, 0.13, 0.22, Vector3.ZERO, Pal.TEAL, Pal.TEAL_D)
	m.torus(0.13, 0.009, Vector3(0, 0.22, 0), Pal.RED)
	add_child(m.node())
	for i in 8:
		solid(Vector3(0.015, 0.2, 0.1), Vector3(cos(i * PI / 4) * 0.125, 0.1, sin(i * PI / 4) * 0.125))
	zone = Zone.make(self, Vector3(0, 0.1, 0), Vector3(0.2, 0.18, 0.2))
	sign_ = title("0", Vector3(0, 0.34, 0), 0.08, Pal.INK)

func _physics_process(_dt: float) -> void:
	for x in zone.items():
		if x.pin_owner or x.tags.has("garder"):
			continue
		total += 1
		sign_.text = str(total)
		Sfx.play("ding", global_position)
		Confetti.burst(self, global_position + Vector3.UP * 0.25, 14)
		x.queue_free()
		scored.emit(total)
