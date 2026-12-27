class_name ItemDef
extends RefCounted
# Fiche d'un objet : forme, poids, comportement. Chaque objet du jeu a son propre fichier dans items/.

var kind := ""
var title := "Truc"
var shape := "box"
var size := Vector3(0.08, 0.08, 0.08)
var mass := 0.25
var food := false
var drink := false
var cook := false            # change de couleur en chauffant
var cut := ""                # devient ça sous le couteau
var pieces := 3
var price := 0.0
var stack := ""              # "on" = on empile dessus, "in" = on remplit
var tool := ""               # script de comportement
var grip = null              # Transform3D : tenue imposée dans la main
var sound := "toc"
var extra := {}              # réglages propres à l'outil

func box(x: float, y: float, z: float) -> void:
	shape = "box"
	size = Vector3(x, y, z)

func ball(r: float) -> void:
	shape = "ball"
	size = Vector3.ONE * r * 2

func cyl(r: float, h: float) -> void:
	shape = "cyl"
	size = Vector3(r * 2, h, r * 2)

func build(_m: MeshKit) -> void:
	pass

func collider() -> Shape3D:
	match shape:
		"ball":
			var s := SphereShape3D.new()
			s.radius = size.x / 2
			return s
		"cyl":
			var c := CylinderShape3D.new()
			c.radius = size.x / 2
			c.height = size.y
			return c
	var b := BoxShape3D.new()
	b.size = size.max(Vector3.ONE * 0.016)
	return b
