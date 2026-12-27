extends Job
# Garage "Ça roulera bien".
var car: Car

func _init() -> void:
	id = "garage"
	total = 8

func music() -> String:
	return "atelier"

func build() -> void:
	Room.make(self, Color("9fc4c9"), Color("8a8fa3"), Color("e2574c"), Pal.ORANGE, false)
	stock([["bombe_rouge", L(-0.3, 0.16)], ["bombe_bleue", L(-0.3, 0.06)], ["bombe_verte", L(-0.18, 0.16)], ["bombe_rose", L(-0.18, 0.06)], ["bombe_or", L(-0.06, 0.16)], ["batterie", L(0.12, 0.08), 90], ["huile", L(0.3, 0.1), 90]])
	delivery(L(0.62, 0.06), "RESTES")
	stock([["roue", R(-0.24, -0.06), -90], ["roue_or", R(0.02, -0.06), -90], ["roue_donut", R(0.28, -0.06), -90], ["antenne", R(0.46, -0.18)], ["canard", R(0.56, -0.18), -90], ["donut", R(0.68, -0.18)], ["plante", R(0.68, 0.0)], ["banane", R(0.82, -0.18)]])

func _bring_car(color: Color) -> void:
	if car:
		var old := car
		for z: SnapZone in [old.wheel, old.battery, old.engine] + old.roof:
			if is_instance_valid(z.item):
				z.item.queue_free()
		Sfx.play("moteur", Vector3(0, 0.7, -1))
		var away := create_tween()
		away.tween_property(old, "position:x", -5.0, 0.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await away.finished
		old.queue_free()
	car = Car.new()
	car.color = color
	car.position = Vector3(5.0, 0, -0.96)
	add_child(car)
	Sfx.play("moteur", Vector3(0, 0.7, -1))
	var tw := create_tween()
	tw.tween_property(car, "position:x", 0.0, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	await tw.finished
	await get_tree().physics_frame

func play() -> void:
	await _bring_car(Color("6fb8d9"))
	car.fit(car.wheel, "roue_plate")
	car.fit(car.battery, "batterie_hs")
	await client(Cast.MAMIE, "Ma voiture fait FLAP FLAP FLAP. C'est grave ?", -0.12, -1.85)
	await goal("roue", "Arrache la roue crevée et clipse une roue neuve à la place.", func(): return is_instance_valid(car.wheel.item) and car.wheel.item.kind != "roue_plate", car.wheel)
	robot.say("Et elle ne démarre plus depuis 1986.")
	await goal("capot", "Appuie sur CAPOT pour ouvrir le moteur.", func(): return car.hood_open, car.hatch)
	await goal("batterie", "Enlève la batterie morte et mets une batterie neuve.", func(): return is_instance_valid(car.battery.item) and car.battery.item.kind == "batterie", car.battery)
	await bye("Elle ronronne ! Je vais faire des dérapages au cimetière !")
	await _bring_car(Pal.WHITE)
	car.fit(car.wheel, "roue")
	car.fit(car.battery, "batterie")
	car.fit(car.engine, "poulpe")
	car.set_oil(0.1)
	await client(Cast.CHANTIER, "Y a un bruit bizarre. Genre... BLOUB.", -0.12, -1.85)
	await goal("ouvrir", "Ouvre le CAPOT et regarde ce qui fait BLOUB.", func(): return car.hood_open, car.hatch)
	await want("poulpe", "Sors le poulpe du moteur et pose-le sur RESTES, à gauche.", func(x): return x.kind == "poulpe", "poulpe")
	robot.say("Gérard ! Je te cherchais partout !")
	await goal("huile", "Remplis l'huile : approche le bidon de la jauge verte (gâchette, ou main fermée).", func(): return car.oil >= 0.99, "huile")
	await bye("Gérard et moi, on vous met cinq étoiles.")
	await _bring_car(Pal.CREAM)
	car.fit(car.wheel, "roue")
	car.fit(car.battery, "batterie")
	await client(Cast.STAR, "Je veux une voiture ROSE. On doit me voir depuis la Lune.", -0.12, -1.85)
	await goal("peinture", "Prends la bombe rose et repeins toute la carrosserie.", func(): return car.is_color(Color("ff6fb0")), "bombe_rose")
	robot.say("Maintenant une roue bling-bling, et TROIS décorations sur le toit !")
	await goal("deco", "Mets la roue dorée et pose 3 objets sur le toit. N'importe lesquels !", func(): return is_instance_valid(car.wheel.item) and car.wheel.item.kind == "roue_or" and car.roof.all(func(z): return is_instance_valid(z.item)), "roue_or")
	await bye("C'est hideux. J'ADORE.")

func order() -> void:
	var tones := {"rouge": Pal.RED, "bleue": Pal.BLUE, "verte": Pal.GREEN}
	var name_: String = tones.keys().pick_random()
	await _bring_car(Pal.WHITE)
	car.fit(car.wheel, "roue_plate")
	car.fit(car.battery, "batterie")
	await client(Cast.anyone(), "Une roue neuve et une peinture %s !" % name_, -0.12, -1.85)
	await goal("extra", "Change la roue et peins la voiture en couleur %s." % name_, func(): return car.is_color(tones[name_]) and is_instance_valid(car.wheel.item) and car.wheel.item.kind != "roue_plate")
	await bye(["Vroum !", "Le contrôle technique va pleurer.", "Je mets ça sur la note de personne."].pick_random())
