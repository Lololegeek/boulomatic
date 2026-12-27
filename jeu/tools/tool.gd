class_name Tool
extends Node
# Base des outils : sait si on est en train de s'en servir.
var item: Item

func _ready() -> void:
	dress.call_deferred()

# Effets et sons de l'outil, ajoutés une fois l'objet en place.
func dress() -> void:
	pass

func in_use() -> bool:
	return item.holder != null and (item.holder.pose.use > 0.5 or item.holder.pose.bare)

func ahead(d: float) -> Vector3:
	return item.global_transform * Vector3(0, 0, -d)

# Cibles fixes (voiture, patient, tignasse) proches d'un point.
func targets(group: String, p: Vector3, r: float) -> Array:
	return get_tree().get_nodes_in_group(group).filter(func(n): return n.global_position.distance_to(p) < r)
