class_name Fryer
extends Machine
# Friteuse : panier en haut on remplit, levier et ça plonge.
var basket: Node3D
var zone: Zone
var lever: Lever
var depth := 0.0
var sound: AudioStreamPlayer3D
var held_items: Array[Item] = []
var puff := 0.0

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.36, 0.2, 0.03), Vector3(0, 0.1, 0.165), Pal.RED, 0.012)
	m.box(Vector3(0.36, 0.2, 0.03), Vector3(0, 0.1, -0.165), Pal.RED, 0.012)
	for s in [-1, 1]:
		m.box(Vector3(0.03, 0.2, 0.36), Vector3(s * 0.165, 0.1, 0), Pal.RED, 0.012)
	m.box(Vector3(0.32, 0.01, 0.32), Vector3(0, 0.1, 0), Color("f2b84a"), 0.0)
	m.box(Vector3(0.2, 0.05, 0.012), Vector3(0, 0.12, 0.182), Pal.CREAM, 0.006)
	add_child(m.node())
	title("FRITEUSE", Vector3(0, 0.12, 0.19), 0.03, Pal.RED)
	solid(Vector3(0.36, 0.08, 0.36), Vector3(0, 0.04, 0))
	for s in [-1, 1]:
		solid(Vector3(0.03, 0.2, 0.36), Vector3(s * 0.165, 0.1, 0))
		solid(Vector3(0.36, 0.2, 0.03), Vector3(0, 0.1, s * 0.165))
	basket = Node3D.new()
	add_child(basket)
	var k := MeshKit.new()
	for i in 6:
		for s in [-1, 1]:
			k.box(Vector3(0.006, 0.09, 0.006), Vector3((i - 2.5) * 0.045, 0.045, s * 0.12), Pal.GREY, 0.001)
			k.box(Vector3(0.006, 0.09, 0.006), Vector3(s * 0.12, 0.045, (i - 2.5) * 0.045), Pal.GREY, 0.001)
	k.box(Vector3(0.25, 0.006, 0.25), Vector3(0, 0.003, 0), Pal.STEEL, 0.001)
	k.box(Vector3(0.25, 0.008, 0.008), Vector3(0, 0.09, 0.12), Pal.GREY, 0.002)
	k.capsule(0.012, 0.16, Vector3(0, 0.1, 0.19), Pal.INK, Vector3(80, 0, 0))
	basket.add_child(k.node())
	zone = Zone.make(basket, Vector3(0, 0.09, 0), Vector3(0.26, 0.18, 0.26))
	lever = Lever.make(self, Vector3(0.24, 0.03, 0), Pal.YELLOW, Vector3.ZERO, false)
	sound = Sfx.loop("friture", self)
	basket.position.y = 0.19

func _physics_process(dt: float) -> void:
	depth = move_toward(depth, 1.0 if lever.on else 0.0, dt * 2.0)
	basket.position.y = lerpf(0.19, 0.065, depth)
	# Ce qu'on lâche dans le panier s'y range.
	for x in zone.items():
		if x.pin_owner == null and x.def.cook and held_items.size() < 6:
			var i := held_items.size()
			held_items.append(x)
			x.pin(self, basket.global_transform * MeshKit.at(Vector3((i % 3 - 1) * 0.07, 0.035 + 0.03 * floorf(i / 3.0), 0.05 * (i % 2 * 2 - 1)), Vector3(0, i * 40, 0)))
			x.set_meta("panier", basket.global_transform.affine_inverse() * x.global_transform)
	puff -= dt
	var frying := false
	for x in held_items:
		if not is_instance_valid(x):
			continue
		x.global_transform = basket.global_transform * (x.get_meta("panier") as Transform3D)
		if depth > 0.9:
			frying = true
			x.add_heat(dt / 4.5 if x.heat < 1.0 else dt / 12.0)
	held_items = held_items.filter(func(x): return is_instance_valid(x))
	if frying and puff < 0.0:
		puff = 0.2
		Puff.make(self, global_position + Vector3.UP * 0.2, Pal.WHITE, 3, 0.05, 0.5)
	if frying != sound.playing:
		sound.playing = frying

func unpin(x: Item) -> void:
	held_items.erase(x)
