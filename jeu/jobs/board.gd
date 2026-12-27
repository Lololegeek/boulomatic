class_name Board
extends Node3D
# Panneau des consignes, à gauche du guichet.
var title: Label3D
var text: Label3D
var big: Label3D

func _ready() -> void:
	position = Vector3(-0.98, 1.6, -1.1)
	rotation_degrees = Vector3(0, 34, 0)
	add_child(MeshKit.new().box(Vector3(0.78, 0.56, 0.04), Vector3.ZERO, Pal.TEAL_D, 0.03).box(Vector3(0.72, 0.4, 0.02), Vector3(0, -0.045, 0.018), Pal.CREAM, 0.02).node())
	title = Fonts.label("", 0.062, Pal.WHITE, Fonts.TITLE)
	title.position = Vector3(0, 0.215, 0.024)
	add_child(title)
	text = Fonts.label("", 0.056, Pal.INK, Fonts.TEXT, 0.66)
	text.position = Vector3(0, -0.045, 0.031)
	text.line_spacing = -6
	add_child(text)
	big = Fonts.label("OK !", 0.24, Pal.GREEN, Fonts.TITLE)
	big.outline_size = 16
	big.outline_modulate = Pal.WHITE
	big.position = Vector3(0, -0.04, 0.05)
	big.rotation_degrees.z = 12
	big.visible = false
	add_child(big)

func head(s: String) -> void:
	title.text = s

func show_goal(count: String, s: String) -> void:
	title.text = count
	text.text = Fonts.french(s)
	big.visible = false

func check() -> void:
	big.visible = true
	big.scale = Vector3.ONE * 2.0
	create_tween().tween_property(big, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
