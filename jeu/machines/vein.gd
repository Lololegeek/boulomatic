extends Node3D
# Zone de piqûre sur le bras.
var patient: Patient

func _ready() -> void:
	add_to_group("recoit")

func receive(liquid: String, _dt: float) -> bool:
	if liquid != "vaccin" or patient.shots >= 8:
		return false
	patient.shots += 1
	if patient.shots >= 4:
		patient.fever = false
	return true
