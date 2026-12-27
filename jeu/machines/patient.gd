class_name Patient
extends Node3D
# Robot couché sur la table d'opération : trappe sur le ventre, genou, bobos, bouche.
signal kicked
var color := Color("8fc7e8")
var hatch: Node3D
var open := false
var heart: SnapZone
var junk: Array[SnapZone] = []
var wounds: Array[SnapZone] = []
var mouth: Zone
var foot: Node3D
var kicks := 0
var shots := 0
var fever := true
var button: PushButton
var face: Node3D
var red: MeshInstance3D

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(1.5, 0.05, 0.46), Vector3(0, 0.025, 0), Pal.MINT, 0.02)
	m.box(Vector3(0.3, 0.07, 0.36), Vector3(-0.56, 0.085, 0), Pal.WHITE, 0.03)
	# coffre ouvert en haut
	for s in [-1, 1]:
		m.box(Vector3(0.52, 0.2, 0.04), Vector3(0, 0.15, s * 0.17), color, 0.018)
		m.box(Vector3(0.04, 0.2, 0.36), Vector3(s * 0.26, 0.15, 0), color, 0.018)
	m.box(Vector3(0.5, 0.02, 0.32), Vector3(0, 0.07, 0), Pal.INK, 0.004)
	m.sphere(0.17, Vector3(-0.46, 0.22, 0), color, Vector3(1.05, 0.95, 1))
	for i in 5:
		m.box(Vector3(0.02, 0.012, 0.028), Vector3(-0.35, 0.3 - absf(i - 2) * 0.004, (i - 2) * 0.036), Pal.INK, 0.004)
	m.capsule(0.05, 0.3, Vector3(0.42, 0.13, 0.09), Pal.STEEL, Vector3(0, 0, 90))
	m.capsule(0.05, 0.42, Vector3(0.48, 0.13, -0.09), Pal.STEEL, Vector3(0, 0, 90))
	m.sphere(0.065, Vector3(0.56, 0.14, 0.09), color)
	m.capsule(0.032, 0.3, Vector3(0.0, 0.11, 0.24), Pal.STEEL, Vector3(0, 0, 90))
	add_child(m.node())
	_solid(Vector3(1.5, 0.05, 0.46), Vector3(0, 0.025, 0))
	_solid(Vector3(0.5, 0.03, 0.32), Vector3(0, 0.065, 0))
	for s in [-1, 1]:
		_solid(Vector3(0.52, 0.2, 0.04), Vector3(0, 0.15, s * 0.17))
		_solid(Vector3(0.04, 0.2, 0.36), Vector3(s * 0.26, 0.15, 0))
	face = Node3D.new()
	face.position = Vector3(-0.52, 0.36, 0)
	for s in [-1, 1]:
		face.add_child(MeshKit.new().sphere(0.055, Vector3(0, 0, s * 0.07), Pal.WHITE).sphere(0.025, Vector3(0.015, 0.042, s * 0.07), Pal.INK).node(false))
	add_child(face)
	red = MeshKit.new().sphere(0.05, Vector3(-0.42, 0.3, 0.13), Pal.RED, Vector3(1, 0.4, 1)).sphere(0.05, Vector3(-0.42, 0.3, -0.13), Pal.RED, Vector3(1, 0.4, 1)).node(false)
	add_child(red)
	foot = preload("res://machines/knee.gd").new()
	foot.position = Vector3(0.58, 0.14, 0.09)
	foot.add_child(MeshKit.new().capsule(0.04, 0.2, Vector3(0.09, 0, 0), Pal.STEEL, Vector3(0, 0, 90)).box(Vector3(0.07, 0.15, 0.09), Vector3(0.2, 0.03, 0), Pal.RED, 0.025).node())
	add_child(foot)
	hatch = Node3D.new()
	hatch.position = Vector3(0, 0.255, -0.18)
	hatch.add_child(MeshKit.new().box(Vector3(0.54, 0.03, 0.37), Vector3(0, 0.015, 0.18), color.lightened(0.15), 0.014).cyl(0.04, 0.014, Vector3(0, 0.032, 0.18), Pal.RED).node())
	add_child(hatch)
	button = PushButton.make(self, Vector3(0.3, 0.05, 0.255), Pal.YELLOW, "OUVRE", 0.036)
	button.pressed.connect(toggle)
	heart = SnapZone.make(self, Vector3(-0.13, 0.15, 0), ["coeur", "coeur_hs"], 0.14)
	for i in 2:
		junk.append(SnapZone.make(self, Vector3(0.04 + i * 0.12, 0.14, 0.02), [], 0.09))
	wounds.append(SnapZone.make(self, Vector3(-0.44, 0.39, 0.03), ["pansement"], 0.13, Vector3(0, 25, 0)))
	wounds.append(SnapZone.make(self, Vector3(0.42, 0.185, 0.1), ["pansement"], 0.12))
	for w in wounds:
		w.add_child(MeshKit.new().box(Vector3(0.06, 0.004, 0.012), Vector3(0, -0.004, 0), Pal.INK, 0.001, Vector3(0, 40, 0)).box(Vector3(0.06, 0.004, 0.012), Vector3(0, -0.004, 0), Pal.INK, 0.001, Vector3(0, -40, 0)).node(false))
	mouth = Zone.make(self, Vector3(-0.33, 0.32, 0), Vector3(0.2, 0.2, 0.24))
	foot.add_to_group("tapable")
	foot.patient = self
	var vein := preload("res://machines/vein.gd").new()
	vein.patient = self
	vein.position = Vector3(0.05, 0.14, 0.26)
	add_child(vein)
	_lock()

func _solid(s: Vector3, p: Vector3) -> void:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = s
	c.shape = x
	b.add_child(c)
	b.position = p
	add_child(b)

func toggle() -> void:
	open = not open
	Sfx.play("levier", global_position)
	create_tween().tween_property(hatch, "rotation:x", -1.75 if open else 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_lock()

func _lock() -> void:
	for z: SnapZone in [heart] + junk:
		z.enabled = open
		if is_instance_valid(z.item):
			z.item.visible = open
			if open:
				z.item.tags.erase("fixe")
			else:
				z.item.tags["fixe"] = true

func put(zone: SnapZone, kind: String) -> void:
	if is_instance_valid(zone.item):
		zone.take().queue_free()
	zone.put(Items.spawn(kind, zone.global_position))
	_lock()

func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	face.position.y = 0.36 + sin(t * 2.0) * 0.004
	red.visible = fever
	if is_instance_valid(heart.item) and open:
		heart.item.model.scale = Vector3.ONE * (1.0 + 0.08 * maxf(0.0, sin(t * (7.0 if heart.item.kind == "coeur" else 2.0))))
