extends Tool
# Tamponne les dossiers d'un coup sec.
var wait := 0.0

func _physics_process(dt: float) -> void:
	wait -= dt
	if item.holder == null or wait > 0.0:
		return
	var foot := item.global_transform * Vector3(0, -0.055, 0)
	for x in Item.all:
		if (x.kind == "dossier" or x.kind == "photo") and x.distance_to(foot) < 0.014:
			wait = 0.6
			if x.tags.has("tampon"):
				return
			x.tags["tampon"] = item.def.extra.marque
			var l := Fonts.label("OUI !" if item.def.extra.marque == "oui" else "NON.", 0.06, item.def.extra.couleur, Fonts.TITLE)
			l.rotation_degrees = Vector3(-90, 0, randf_range(-20, 20))
			l.position = Vector3(0, x.def.size.y / 2 + 0.003, 0.03)
			x.model.add_child(l)
			Sfx.play("tampon", foot)
			item.holder.rumble(1.0, 0.07)
			return
