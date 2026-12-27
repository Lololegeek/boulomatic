class_name RollerGrill
extends Machine
# Rouleaux à saucisses : toujours chaudes, jamais fraîches.
func _ready() -> void:
	var m := MeshKit.new().box(Vector3(0.34, 0.05, 0.24), Vector3(0, 0.025, 0), Pal.STEEL, 0.012)
	for i in 5:
		m.cyl(0.014, 0.3, Vector3(0, 0.058, (i - 2) * 0.042), Pal.GREY, 0.003, Vector3(0, 0, 90))
	add_child(m.node())
	solid(Vector3(0.34, 0.06, 0.24), Vector3(0, 0.03, 0))
	for i in 2:
		Spawner.make(self, "saucisse", Vector3(0, 0.068, (i * 2 - 1) * 0.045), Vector3.ZERO, func(x): x.heat = 1.0; x._refresh())
