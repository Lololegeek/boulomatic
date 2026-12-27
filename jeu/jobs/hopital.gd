extends Job
# Urgences robotiques.
var patient: Patient
var bin: Basket

func _init() -> void:
	id = "hopital"
	total = 8

func music() -> String:
	return "ascenseur"

func build() -> void:
	Room.make(self, Color("cdeee8"), Color("8fc4cf"), Color("f2f6f5"), Pal.TEAL)
	patient = Patient.new()
	patient.position = F(0, 0.03)
	add_child(patient)
	stock([["marteau", L(-0.26, 0.1), 90], ["thermometre", L(-0.1, 0.1), 90], ["seringue", L(0.06, 0.1), 90], ["pansement", L(0.24, 0.14), 90], ["pansement", L(0.24, -0.02), 90], ["banane", L(0.5, 0.1)]])
	stock([["coeur", R(-0.28, -0.14), -90], ["coeur", R(-0.12, -0.14), -90], ["papier_wc", R(0.76, -0.14)]])
	bin = Basket.new()
	bin.setup(self, R(0.36, -0.06), -90)

func play() -> void:
	patient.put(patient.heart, "coeur_hs")
	patient.put(patient.junk[0], "chaussette")
	patient.put(patient.junk[1], "canard")
	await client(Cast.DOC, "Docteur ! Il a clignoté puis fait « pouet ». On commence par les réflexes.", 0.25)
	await goal("reflexes", "Prends le marteau et tape 2 fois sur le genou.", func(): return patient.kicks >= 2, "marteau")
	robot.say("Il a de sacrés ressorts. Et la température ?")
	await goal("temperature", "Approche le thermomètre de sa bouche.", func(): return Item.all.any(func(x): return x.kind == "thermometre" and x.pin_owner == null and patient.mouth.inside(x.global_transform * Vector3(0, 0, -0.06))), "thermometre")
	robot.say("200 degrés ! Parfait pour une pizza, mauvais pour lui !")
	Sfx.play("bip", patient.global_position)
	await goal("piqure", "Fais-lui une piqûre d'huile fraîche dans le bras (devant toi).", func(): return not patient.fever, "seringue")
	robot.say("Il refroidit. Ouvrons, juste pour voir.")
	await goal("ouvrir", "Appuie sur OUVRE.", func(): return patient.open, patient.button)
	robot.say("Mais... qui a rangé ses affaires là-dedans ?!")
	await goal("vider", "Retire la chaussette et le canard, et jette-les dans la corbeille.", func(): return bin.total >= 2 and patient.junk.all(func(z): return not is_instance_valid(z.item)), "chaussette")
	await goal("coeur", "Retire le cœur rouillé et mets un cœur neuf.", func(): return is_instance_valid(patient.heart.item) and patient.heart.item.kind == "coeur", patient.heart)
	robot.say("Ça bat ! On referme avant qu'il voie la facture.")
	await goal("fermer", "Referme la trappe, puis colle un pansement sur chaque bobo (croix noires).", func(): return not patient.open and patient.wounds.all(func(z): return is_instance_valid(z.item)), "pansement")
	patient.foot.whack()
	await bye("Il est sauvé ! Moins bien rangé, mais sauvé !")
	await goal("fruit", "Une banane par jour éloigne le docteur. Mange-la avant qu'on te voie.", func(): return eaten.has("banane"), "banane")

func order() -> void:
	for w in patient.wounds:
		if is_instance_valid(w.item):
			w.take().queue_free()
	patient.shots = 0
	patient.fever = true
	patient.open = true
	patient.toggle()
	patient.put(patient.heart, "coeur_hs")
	patient.put(patient.junk[0], ["reveil", "donut", "poulpe", "chaussette", "canard"].pick_random())
	await client([Cast.DOC, Cast.MAMIE].pick_random(), "Un autre ! Le cœur lâche ET il y a un truc dedans !", 0.25)
	await goal("extra", "Piqûre, truc à enlever, cœur neuf, on referme.", func(): return not patient.fever and not patient.open and is_instance_valid(patient.heart.item) and patient.heart.item.kind == "coeur" and not is_instance_valid(patient.junk[0].item))
	await bye(["Un miracle !", "La médecine, c'est du Lego.", "Au suivant !"].pick_random())
