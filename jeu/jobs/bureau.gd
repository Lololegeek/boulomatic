extends Job
# L'open space.
var pc: Computer
var phone: Phone
var copier: Copier
var coffee: DrinkMachine
var shredder: Shredder
var basket: Basket

func _init() -> void:
	id = "bureau"
	total = 8

func music() -> String:
	return "ascenseur"

func build() -> void:
	Room.make(self, Color("bcd3e8"), Color("7d8bb0"), Color("d7a878"), Pal.BLUE)
	basket = Basket.new()
	basket.setup(self, F(-1.14, -0.06))
	pc = Computer.new()
	pc.setup(self, F(-0.58, 0.06))
	phone = Phone.new()
	phone.setup(self, F(0.98, -0.08))
	delivery(F(0.2, 0.02))
	stock([["tampon_oui", F(0.56, 0.1)], ["tampon_non", F(0.68, 0.1)], ["agrafeuse", F(0.62, -0.12), 20]])
	copier = Copier.new()
	copier.setup(self, L(0.1, -0.02), 90)
	stock([["boulette", L(0.52, 0.14)], ["boulette", L(0.52, 0.0)], ["plante", L(0.72, 0.1)], ["photo", L(0.72, -0.1)]])
	coffee = DrinkMachine.make(self, R(-0.14, 0.05), "CAFÉ", "tasse", {"cafe": Color("6b4226"), "lait": Pal.CREAM}, Color("8a5a44"), -90)
	stock([["tasse", R(0.12, -0.16)], ["donut", R(0.28, -0.16)], ["donut", R(0.28, 0.0)]])
	shredder = Shredder.new()
	shredder.setup(self, R(0.62, -0.05), -90)

func play() -> void:
	await goal("allumer", "Bienvenue au bureau ! Appuie sur ON pour allumer l'ordinateur.", func(): return pc.power.on, pc.power)
	await goal("mail", "Tape sur le clavier n'importe comment jusqu'à ce que l'e-mail parte.", func(): return pc.sent_count > 0, pc)
	await client(Cast.PATRON, "Humain ! CAFÉ. Mon huile est tiède.", 0.35)
	await want("cafe", "Mets une tasse sous la machine, appuie sur le bouton marron et sers le patron.", func(x): return x.kind == "tasse" and x.tags.has("cafe"), "tasse")
	robot.say("Bien. Maintenant tamponne ces 3 dossiers. OUI, NON, je m'en fiche, je ne lis jamais.")
	for i in 3:
		var d := Items.spawn("dossier", F(0.02 + i * 0.18, 0.02) + Vector3.UP * (0.05 + i * 0.03))
		d.tags["garder"] = true
	await goal("tampons", "Frappe les 3 dossiers avec un tampon OUI ou NON.", func(): return Item.all.filter(func(x): return x.kind == "dossier" and x.tags.has("tampon")).size() >= 3, "tampon_oui")
	await bye("Trois destins scellés. Belle matinée.")
	for x in Item.all:
		if x.kind == "dossier":
			x.queue_free()
	phone.ring()
	await goal("telephone", "Le téléphone sonne ! Décroche et porte le combiné à ton oreille.", func(): return not phone.ringing, phone)
	await client(Cast.NOEUD, "Allô, c'était moi. J'étais juste là. Tu peux me PHOTOCOPIER un donut ?", 0.35)
	await want("copie", "Pose un donut sur la vitre de la photocopieuse, appuie sur le bouton vert, et donne la copie.", func(x): return x.kind == "donut" and x.tags.has("copie"), "donut")
	await bye("La copie est meilleure que l'original. Troublant.")
	await client(Cast.PATRON, "L'INSPECTION ARRIVE ! Fais disparaître ces dossiers ! VITE !", 0.35)
	for i in 3:
		var d := Items.spawn("compromettant", F(0.05 + i * 0.16, 0.02) + Vector3.UP * (0.05 + i * 0.03))
		d.tags["preuve"] = true
	await goal("broyer", "Mets les 3 dossiers rouges dans le BROYEUR.", func(): return int(shredder.count.get("compromettant", 0)) >= 3 or Items.nearest("compromettant", Vector3.ZERO) == null, "compromettant")
	await bye("Quels dossiers ? Voilà. Parfait.")
	await goal("paniers", "Plus rien à faire. Lance 3 boulettes dans la corbeille, comme un pro.", func(): return basket.total >= 3, "boulette")

func order() -> void:
	var jobs := [
		["Un café au lait !", "Tasse avec du lait (bouton clair).", func(x): return x.kind == "tasse" and x.tags.has("lait")],
		["Il me faut un double de cette plante !", "Photocopie une plante.", func(x): return x.kind == "plante" and x.tags.has("copie")],
		["Une photo validée, s'il vous plaît.", "Photo avec le tampon OUI.", func(x): return x.kind == "photo" and x.tags.get("tampon", "") == "oui"],
		["Un donut. C'est pour une réunion.", "Un donut, original ou pas.", func(x): return x.kind == "donut"],
		["L'agrafeuse. Personne ne sait pourquoi.", "Donne l'agrafeuse.", func(x): return x.kind == "agrafeuse"]]
	var m: Array = jobs.pick_random()
	await client(Cast.anyone(), m[0], 0.35)
	await want("extra", m[1], m[2])
	await bye(["Synergie !", "On en reparle en réunion.", "Je transmets à personne."].pick_random())
