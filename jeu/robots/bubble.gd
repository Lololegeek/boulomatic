class_name Bubble
extends Node3D
# Bulle de texte, toujours face au joueur.
var back: MeshInstance3D
var label: Label3D
var zoom := 1.0

func _ready() -> void:
	label = Fonts.label("", 0.068, Pal.INK, Fonts.TEXT, 1.15)
	label.position.z = 0.012
	label.line_spacing = -8
	back = MeshInstance3D.new()
	back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(back)
	add_child(label)
	visible = false

func show_text(s: String) -> void:
	s = Fonts.french(s)
	label.text = s
	var f := Fonts.TEXT.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_CENTER, label.width, 64) * label.pixel_size
	var w := maxf(0.3, f.x + 0.12)
	var h := f.y * 0.95 + 0.08
	var m := MeshKit.new().box(Vector3(w, h, 0.02), Vector3(0, h / 2, 0), Pal.WHITE, 0.035)
	m.box(Vector3(0.07, 0.07, 0.014), Vector3(0, 0.005, 0), Pal.WHITE, 0.005, Vector3(0, 0, 45))
	back.mesh = m.mesh()
	label.position.y = h / 2
	visible = true
	scale = Vector3.ONE * 0.2
	create_tween().tween_property(self, "scale", Vector3.ONE * zoom, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func hide_text() -> void:
	visible = false

func _process(_dt: float) -> void:
	if visible and Game.player:
		var d := Game.player.camera.global_position - global_position
		global_rotation = Vector3(0, atan2(d.x, d.z), 0)
