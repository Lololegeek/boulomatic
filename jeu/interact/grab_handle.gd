class_name GrabHandle
extends Node3D
# Base de tout ce qui se tire sans se prendre : leviers, cordons, tiroirs.
static var all: Array[GrabHandle] = []
var enabled := true
var hand: Hand
var reach := 0.03

func _enter_tree() -> void:
	all.append(self)

func _exit_tree() -> void:
	all.erase(self)

func knob() -> Vector3:
	return global_position

func distance_to(p: Vector3) -> float:
	return maxf(0.0, knob().distance_to(p) - reach)

func grab(h: Hand) -> void:
	hand = h

func drag(_h: Hand, _p: Vector3) -> void:
	pass

func drop() -> void:
	hand = null
