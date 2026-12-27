extends Node
# État global : joueur, lieu courant, sauvegarde, options rigolotes.

const SAVE := "user://boulomatic.json"
var world: Node3D
var player: Player
var place: Node3D
var done := {}
var options := {"lune": false, "geantes": false, "rebond": false}
var busy := false

func start(root: Node3D) -> void:
	world = root
	_load()
	player = Player.new()
	root.add_child(player)
	go_hub()

func go_hub() -> void:
	_swap(func(): return preload("res://hub/hub.gd").new())

func go_job(id: String) -> void:
	_swap(func(): return load(Jobs.LIST[id].script).new())

func _swap(make: Callable) -> void:
	if busy:
		return
	busy = true
	await player.fade(1.0)
	player.drop_all()
	if place:
		place.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	var root := Node3D.new()
	root.name = "Objets"
	place = make.call()
	place.add_child(root)
	Items.root = root
	world.add_child(place)
	apply_options()
	await player.fade(0.0)
	busy = false

func complete(id: String) -> void:
	done[id] = int(done.get(id, 0)) + 1
	_save()

func toggle(option: String) -> void:
	options[option] = not options[option]
	apply_options()
	_save()

func apply_options() -> void:
	PhysicsServer3D.area_set_param(get_viewport().find_world_3d().space, PhysicsServer3D.AREA_PARAM_GRAVITY, 1.6 if options.lune else 9.8)
	for h in Hand.both:
		h.giant = options.geantes

func _save() -> void:
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"done": done, "options": options}))

func _load() -> void:
	if not FileAccess.file_exists(SAVE):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if d is Dictionary:
		done = d.get("done", {})
		options.merge(d.get("options", {}), true)
