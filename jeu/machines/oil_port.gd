extends Node3D
# Bouchon d'huile de la voiture.
var car: Car

func _ready() -> void:
	add_to_group("recoit")

func receive(liquid: String, _dt: float) -> bool:
	if liquid != "huile" or not car.hood_open or car.oil >= 1.0:
		return false
	car.set_oil(car.oil + 0.12)
	return true
