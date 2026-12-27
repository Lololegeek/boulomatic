class_name HandPose
extends RefCounted
# Pose d'une main, identique quelle que soit la source (caméras du casque, manette, robot de test).
# Repère "frame" : -Z vers les doigts, +Y vers le pouce, paume vers l'intérieur.
var valid := false
var bare := false                       # vrai = mains nues
var frame := Transform3D.IDENTITY
var joints := PackedVector3Array()
var grab := 0.0
var use := 0.0

func _init() -> void:
	joints.resize(XRHandTracker.HAND_JOINT_MAX)

func tip() -> Vector3:
	return joints[XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP]

func thumb() -> Vector3:
	return joints[XRHandTracker.HAND_JOINT_THUMB_TIP]
