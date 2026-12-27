class_name Item
extends RigidBody3D
# Un objet qu'on peut attraper, lancer, cuire, couper, empiler, manger...

static var all: Array[Item] = []

var def: ItemDef
var kind := ""
var model: MeshInstance3D
var holder: Hand
var grab_xf := Transform3D.IDENTITY
var pin_owner: Object        # support qui le tient en place
var host: Item               # assiette, sac... dans lequel il est
var contents: Array[Item] = []
var tags := {}
var heat := 0.0
var tint := Color.WHITE
var bites := 0
var age := 0.0
var _own: StandardMaterial3D
var _quiet := 0.0
var _settle := 0.0
var home := Vector3.ZERO     # où il revient s'il se perd

func setup(d: ItemDef, mesh: Mesh) -> void:
	def = d
	kind = d.kind
	mass = d.mass
	collision_layer = 2
	collision_mask = 1 | 2 | 4
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 1
	angular_damp = 1.5
	linear_damp = 0.15
	var pm := PhysicsMaterial.new()
	pm.friction = 0.8
	pm.bounce = 0.75 if Game.options.rebond else (0.35 if d.shape == "ball" else 0.05)
	physics_material_override = pm
	var c := CollisionShape3D.new()
	c.shape = d.collider()
	add_child(c)
	model = MeshInstance3D.new()
	model.mesh = mesh
	add_child(model)
	if d.tool != "":
		var t: Node = load(d.tool).new()
		t.set("item", self)
		add_child(t)
	body_entered.connect(_on_hit)

func _enter_tree() -> void:
	if not all.has(self):
		all.append(self)

func _exit_tree() -> void:
	all.erase(self)

func _physics_process(dt: float) -> void:
	age += dt
	_quiet -= dt
	if _settle > 0.0:
		_settle -= dt
		if holder == null and host == null and pin_owner == null:
			_try_settle()
	if global_position.y < -1.0:
		if tags.has("garder"):
			global_position = home + Vector3.UP * 0.1
			linear_velocity = Vector3.ZERO
		else:
			queue_free()

func _on_hit(_other: Node) -> void:
	if _quiet > 0.0 or holder:
		return
	var v := linear_velocity.length()
	if v > 0.7:
		_quiet = 0.12
		Sfx.play(def.sound, global_position, clampf(v / 4.0, 0.15, 1.0), randf_range(0.9, 1.12))

# --- Prise en main ---
func distance_to(p: Vector3) -> float:
	var l := global_transform.affine_inverse() * p
	var h := def.size * scale_now() / 2.0
	return (l - l.clamp(-h, h)).length()

func scale_now() -> float:
	return model.scale.x

func hold(hand: Hand) -> void:
	if host:
		host.detach(self)
	if pin_owner:
		var o := pin_owner
		pin_owner = null
		o.call("unpin", self)
	if holder:
		holder.forget()
	unfreeze()
	holder = hand
	gravity_scale = 0.0
	if def.grip != null:
		grab_xf = def.grip
		if hand.side == 0:
			grab_xf.origin.x *= -1.0
	else:
		grab_xf = hand.frame.affine_inverse() * global_transform

func release(vel: Vector3, ang: Vector3) -> void:
	holder = null
	gravity_scale = 1.0
	linear_velocity = vel
	angular_velocity = ang
	_settle = 0.7
	_try_settle()

# Juste après le lâcher, l'objet peut encore tomber dans un sac, sur une assiette, sur un support...
func _try_settle() -> void:
	if linear_velocity.length() < 1.8 and (SnapZone.try_snap(self) or Stacker.try_attach(self)):
		_settle = 0.0

func unfreeze() -> void:
	freeze = false
	sleeping = false
	collision_layer = 2
	collision_mask = 1 | 2 | 4

func pin(owner_: Object, where: Transform3D) -> void:
	pin_owner = owner_
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	freeze = true
	collision_layer = 0
	collision_mask = 0
	global_transform = where

# --- Récipients ---
func attach(x: Item) -> void:
	x.host = self
	x.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	x.freeze = true
	x.collision_layer = 0
	x.collision_mask = 0
	x.reparent(self, true)
	contents.append(x)
	Stacker.layout(self)
	Sfx.play("plop", global_position, 0.5)

func detach(x: Item) -> void:
	contents.erase(x)
	x.host = null
	x.reparent(Items.root, true)
	x.unfreeze()
	Stacker.layout(self)

func has_all(kinds: Array) -> bool:
	for k in kinds:
		if not has(k):
			return false
	return true

func has(k: String) -> bool:
	return contents.any(func(c): return c.kind == k or c.tags.has(k)) or tags.has(k)

# --- Apparence ---
func recolor(c: Color) -> void:
	tint = c
	_refresh()

func add_heat(amount: float) -> void:
	if not def.cook:
		return
	var before := int(heat)
	heat = min(heat + amount, 2.5)
	if int(heat) != before:
		Sfx.play("ding" if int(heat) == 1 else "pschit", global_position, 0.7)
	_refresh()

func cooked() -> bool:
	return heat >= 1.0 and heat < 2.0

func burnt() -> bool:
	return heat >= 2.0

func _refresh() -> void:
	if _own == null:
		_own = MeshKit.mat().duplicate()
		model.material_override = _own
	var c := tint
	if def.cook:
		c = c.lerp(Color(0.72, 0.47, 0.26), clampf(heat, 0.0, 1.0) * 0.75)
		c = c.lerp(Color(0.13, 0.1, 0.1), clampf(heat - 1.0, 0.0, 1.0))
	_own.albedo_color = c

# --- Miam ---
func bite() -> void:
	bites += 1
	if def.drink:
		Sfx.play("glouglou", global_position)
	else:
		Sfx.play("croc", global_position, 1.0, randf_range(0.9, 1.1))
	if bites >= 3 or def.drink:
		if holder:
			holder.forget()
		queue_free()
	else:
		model.scale = Vector3.ONE * (1.0 - bites * 0.27)
