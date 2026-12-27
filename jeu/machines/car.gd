class_name Car
extends Node3D
# La voiture au garage : carrosserie à peindre, roue, capot, batterie, réservoir d'huile et surprise dans le moteur.
var color := Color("6fb8d9")
var skin: StandardMaterial3D
var shell: MeshInstance3D
var wheel: SnapZone
var battery: SnapZone
var engine: SnapZone
var roof: Array[SnapZone] = []
var hood: Node3D
var hood_open := false
var oil := 1.0
var gauge: MeshInstance3D
var hatch: PushButton
var painted := {}

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(1.9, 0.34, 0.62), Vector3(0, 0.5, 0), Pal.WHITE, 0.09)
	m.box(Vector3(0.95, 0.34, 0.56), Vector3(-0.25, 0.8, 0), Pal.WHITE, 0.1)
	shell = m.node()
	skin = MeshKit.mat().duplicate()
	skin.albedo_color = color
	shell.material_override = skin
	add_child(shell)
	var d := MeshKit.new()
	d.box(Vector3(0.36, 0.2, 0.02), Vector3(-0.46, 0.81, 0.275), Pal.SKY, 0.03)
	d.box(Vector3(0.36, 0.2, 0.02), Vector3(-0.04, 0.81, 0.275), Pal.SKY, 0.03)
	d.box(Vector3(1.94, 0.07, 0.66), Vector3(0, 0.36, 0), Pal.CREAM, 0.03)
	d.box(Vector3(0.1, 0.02, 0.02), Vector3(-0.02, 0.6, 0.315), Pal.GREY, 0.008)
	d.sphere(0.07, Vector3(0.94, 0.54, 0.2), Pal.YELLOW, Vector3(0.6, 1, 1))
	d.box(Vector3(0.05, 0.1, 0.12), Vector3(-0.94, 0.54, 0.2), Pal.RED, 0.02)
	d.torus(0.105, 0.045, Vector3(-0.6, 0.3, 0.27), Pal.INK, Vector3(90, 0, 0))
	d.cyl(0.075, 0.06, Vector3(-0.6, 0.3, 0.27), Pal.GREY, 0.012, Vector3(90, 0, 0))
	d.cyl(0.19, 0.05, Vector3(0.52, 0.34, 0.285), Pal.INK, 0.01, Vector3(90, 0, 0))
	for x in [-0.6, 0.55]:
		d.box(Vector3(0.12, 0.2, 0.3), Vector3(x, 0.1, -0.05), Pal.ORANGE, 0.03)
	# compartiment moteur
	d.box(Vector3(0.5, 0.02, 0.5), Vector3(0.6, 0.672, 0), Pal.INK, 0.006)
	d.box(Vector3(0.16, 0.06, 0.3), Vector3(0.6, 0.7, -0.06), Pal.STEEL, 0.015)
	add_child(d.node())
	_solid(Vector3(1.9, 0.62, 0.6), Vector3(0, 0.36, 0))
	_solid(Vector3(0.95, 0.34, 0.56), Vector3(-0.25, 0.8, 0))
	hood = Node3D.new()
	hood.position = Vector3(0.6, 0.69, -0.28)
	var h := MeshKit.new().box(Vector3(0.58, 0.05, 0.58), Vector3(0, 0.03, 0.29), Pal.WHITE, 0.022).node()
	h.material_override = skin
	hood.add_child(h)
	add_child(hood)
	hatch = PushButton.make(self, Vector3(0.98, 0.7, 0.2), Pal.YELLOW, "CAPOT", 0.036)
	hatch.pressed.connect(toggle_hood)
	wheel = SnapZone.make(self, Vector3(0.52, 0.34, 0.35), ["roue", "roue_plate", "roue_or", "roue_donut"], 0.24)
	battery = SnapZone.make(self, Vector3(0.44, 0.745, 0.1), ["batterie", "batterie_hs"], 0.17)
	engine = SnapZone.make(self, Vector3(0.76, 0.755, 0.08), [], 0.13)
	battery.enabled = false
	engine.enabled = false
	for i in 3:
		roof.append(SnapZone.make(self, Vector3(-0.55 + i * 0.28, 1.03, 0.02), [], 0.15))
	gauge = MeshKit.new().cyl(0.02, 0.08, Vector3(0, 0.04, 0), Pal.LIME, 0.004).node(false)
	gauge.position = Vector3(0.6, 0.73, 0.16)
	add_child(gauge)
	add_to_group("peignable")
	var port := preload("res://machines/oil_port.gd").new()
	port.car = self
	port.position = Vector3(0.6, 0.76, 0.16)
	add_child(port)
	_hide_engine()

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

func toggle_hood() -> void:
	hood_open = not hood_open
	Sfx.play("levier", global_position)
	create_tween().tween_property(hood, "rotation:x", -1.25 if hood_open else 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hide_engine()

func _hide_engine() -> void:
	battery.enabled = hood_open
	engine.enabled = hood_open
	gauge.visible = hood_open
	for z in [battery, engine]:
		if is_instance_valid(z.item):
			z.item.visible = hood_open
			if hood_open:
				z.item.tags.erase("fixe")
			else:
				z.item.tags["fixe"] = true

func fit(zone: SnapZone, kind: String) -> Item:
	if is_instance_valid(zone.item):
		zone.take().queue_free()
	var x := Items.spawn(kind, zone.global_position)
	zone.put(x)
	_hide_engine()
	return x

func set_oil(v: float) -> void:
	oil = clampf(v, 0.0, 1.0)
	gauge.scale.y = maxf(0.05, oil)

func paint(c: Color, p: Vector3, dt: float) -> bool:
	var l := to_local(p)
	if absf(l.x) > 1.05 or l.y < 0.2 or l.y > 1.15 or absf(l.z) > 0.5:
		return false
	skin.albedo_color = skin.albedo_color.lerp(c, minf(1.0, dt * 1.1))
	return true

func is_color(c: Color) -> bool:
	var a := skin.albedo_color
	return absf(a.r - c.r) + absf(a.g - c.g) + absf(a.b - c.b) < 0.3
