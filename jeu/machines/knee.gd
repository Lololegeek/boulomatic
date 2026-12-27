extends Node3D
# Réflexe du genou : la jambe part toute seule.
var patient: Patient

func whack() -> void:
	patient.kicks += 1
	Sfx.play("boing", global_position)
	var tw := create_tween()
	tw.tween_property(self, "rotation:z", 1.3, 0.12)
	tw.tween_property(self, "rotation:z", 0.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	patient.kicked.emit()
