class_name Player
extends XROrigin3D
# Le corps du joueur : tête, mains, bouche, rotation par crans. Sans casque, mode écran pour tester.

const EYE := 1.6
var camera: XRCamera3D
var hands: Array[Hand] = []
var veil: MeshInstance3D
var flat := true
var _turned := false
var _chew := 0.0
var _calibrated := 0.0
var _menu := 0.0

func _ready() -> void:
	flat = not get_viewport().use_xr
	camera = XRCamera3D.new()
	camera.near = 0.05
	camera.far = 60.0
	add_child(camera)
	camera.current = true
	for i in 2:
		var h := Hand.new(i)
		hands.append(h)
		add_child(h)
	_make_veil()
	if flat:
		camera.position.y = EYE
		add_child(preload("res://player/desktop.gd").new())

func _make_veil() -> void:
	veil = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.2
	s.height = 0.4
	s.radial_segments = 12
	s.rings = 6
	s.flip_faces = true
	veil.mesh = s
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.09, 0.42, 0.45, 1.0)
	m.no_depth_test = true
	m.render_priority = 100
	veil.material_override = m
	camera.add_child(veil)

func fade(to: float) -> void:
	veil.visible = true
	var t := create_tween()
	t.tween_property(veil.material_override, "albedo_color:a", to, 0.35)
	await t.finished
	veil.visible = to > 0.01

# Ajuste la hauteur pour que tout le monde (grand, petit, assis) ait les plans de travail à la bonne place.
func calibrate() -> void:
	if flat:
		return
	var h := camera.position.y
	if h > 0.4:
		position.y = clampf(EYE - h, -0.35, 0.85)

func drop_all() -> void:
	for h in hands:
		if h.held:
			h.let_go()

func mouth() -> Vector3:
	return camera.global_transform * Vector3(0, -0.09, -0.07)

func _physics_process(dt: float) -> void:
	Hand.refresh_pokes()
	if not flat and _calibrated < 1.5:
		_calibrated += dt
		if _calibrated >= 1.5:
			calibrate()
	_chew -= dt
	if _chew <= 0.0:
		for h in hands:
			if is_instance_valid(h.held) and h.held is Item and (h.held.def.food or h.held.def.drink) and h.held.distance_to(mouth()) < 0.07:
				_chew = 0.55
				var it: Item = h.held
				if Game.place and Game.place.has_method("on_eat"):
					Game.place.on_eat(it)
				it.bite()
				h.rumble(0.6, 0.08)
				if randf() < 0.18:
					Sfx.play("rot", mouth())
				break
	_snap_turn()
	_menu_button(dt)

# Bouton menu maintenu une seconde : retour au hall.
func _menu_button(dt: float) -> void:
	var down := hands.any(func(h): return h.grip_node and h.grip_node.is_button_pressed("menu_button"))
	_menu = _menu + dt if down else 0.0
	if _menu > 1.0:
		_menu = -99.0
		Game.go_hub()

func _snap_turn() -> void:
	var x := 0.0
	for h in hands:
		if h.grip_node:
			var v := h.grip_node.get_vector2("primary")
			if absf(v.x) > absf(x):
				x = v.x
	if absf(x) < 0.4:
		_turned = false
	elif absf(x) > 0.7 and not _turned:
		_turned = true
		var pivot := camera.global_position
		var r := Basis(Vector3.UP, -signf(x) * PI / 6)
		global_transform = Transform3D(r * global_basis, pivot + r * (global_position - pivot))
