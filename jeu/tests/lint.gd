extends Node
# Charge tous les scripts et fabrique tous les objets, pour repérer les erreurs d'un coup.
func _ready() -> void:
	_scan("res://")
	Items.root = Node3D.new()
	add_child(Items.root)
	var tris := 0
	for k in ItemIndex.WHERE:
		var it := Items.spawn(k, Vector3.ZERO)
		var n: int = it.model.mesh.get_faces().size() / 3
		tris += n
		if n > 2600:
			print("lourd : ", k, " ", n, " triangles")
		var b := it.model.mesh.get_aabb()
		var gap := (b.size - it.def.size).abs()
		if maxf(gap.x, maxf(gap.y, gap.z)) > 0.05:
			print("taille douteuse : ", k, " maillage ", b.size.snapped(Vector3.ONE * 0.001), " fiche ", it.def.size)
	print(ItemIndex.WHERE.size(), " objets, ", tris, " triangles")
	get_tree().quit()

func _scan(dir: String) -> void:
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with(".") and d != "android" and d != "addons":
			_scan(dir.path_join(d))
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			var s: GDScript = load(dir.path_join(f))
			if s == null or not s.can_instantiate():
				print("KO ", dir.path_join(f))
