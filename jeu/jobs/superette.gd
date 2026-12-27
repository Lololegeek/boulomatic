extends Job
# Ouvert 25 heures sur 24.
var scanner: Scanner
var slush: DrinkMachine

func _init() -> void:
	id = "superette"
	total = 7

func build() -> void:
	Room.make(self, Color("d9ccf0"), Color("6d9ec9"), Color("f2b45c"), Pal.PURPLE)
	scanner = Scanner.new()
	scanner.setup(self, F(-0.42, 0.05))
	delivery(F(0.24, 0.0))
	stock([["sac", F(0.62, -0.1)], ["piece", F(0.86, 0.12)], ["piece", F(0.94, 0.12)], ["billet", F(1.1, 0.12)], ["billet", F(1.1, 0.0)]])
	add_child(MeshKit.new().box(Vector3(0.44, 0.012, 0.26), F(1.0, 0.07) + Vector3.UP * 0.002, Pal.INK, 0.006).node(false))
	stock([["chips", L(-0.28, 0.12), 90], ["chips", L(-0.28, -0.1), 90], ["soda", L(-0.1, 0.16)], ["soda", L(-0.1, 0.04)], ["lait", L(0.08, 0.14)], ["papier_wc", L(0.26, 0.14)], ["magazine", L(0.48, 0.1), 90], ["canard", L(0.7, 0.14), 90], ["reveil", L(0.7, -0.05), 90], ["glace", L(0.26, -0.04)]])
	var grill := RollerGrill.new()
	grill.setup(self, R(-0.24, 0.02), -90)
	stock([["painhd", R(0.06, -0.14), 90], ["ketchup", R(0.2, -0.2)], ["moutarde", R(0.2, -0.08)], ["donut", R(0.33, -0.14)], ["gobelet", R(0.76, -0.16)], ["gobelet", R(0.76, 0.0)]])
	slush = DrinkMachine.make(self, R(0.53, 0.05), "GRANITA", "gobelet", {"rouge": Pal.RED, "bleu": Pal.BLUE, "vert": Pal.GREEN}, Pal.TEAL, -90)

func _bring(kinds: Array) -> void:
	for i in kinds.size():
		Items.spawn(kinds[i], F(0.08 + i * 0.13, -0.02 + 0.06 * (i % 2)) + Vector3.UP * 0.14)

func play() -> void:
	await client(Cast.MAMIE, "Bonjour mon petit. Voilà mes courses. Prends ton temps, je suis immortelle.")
	scanner.reset()
	_bring(["lait", "papier_wc", "canard", "soda"])
	await goal("scanner", "Passe 4 articles au-dessus de la vitre du scanner. Bip !", func(): return scanner.count >= 4, "canard")
	robot.say("Dans un sac, s'il te plaît, sinon ça roule partout.")
	await want("sac", "Mets un sac sur le tapis et range au moins 3 articles dedans.", func(x): return x.kind == "sac" and x.contents.size() >= 3, "sac")
	await bye("Je paierai la prochaine fois. Ou jamais.")
	await client(Cast.GAMIN, "J'ai payé avec un billet de 10 pour un truc à 3. Rends-moi 7 !")
	await goal("monnaie", "Pose exactement 7 € sur le tapis (billets de 5, pièces de 1).", func(): return _cash() == 7, "billet")
	for x in zone.items():
		if x.def.extra.has("valeur"):
			robot.take(x)
	await pause(0.8)
	await bye("Hihi, en vrai j'avais pas payé.")
	await client(Cast.CHANTIER, "Un hot-dog ketchup-moutarde. C'est mon carburant.")
	await want("hotdog", "Saucisse dans le pain, un coup de ketchup, un coup de moutarde (gâchette, ou main fermée).", func(x): return x.kind == "painhd" and x.has_all(["saucisse", "ketchup", "moutarde"]), "painhd")
	await bye("Plein sans plomb, avec oignons. Je t'aime.")
	await client(Cast.STAR, "Une granita BLEUE. Bleue comme mes yeux. Enfin, comme mes diodes.")
	await want("granita", "Mets un gobelet sous la machine et appuie sur le bouton bleu.", func(x): return x.kind == "gobelet" and x.tags.has("bleu"), "gobelet")
	await bye("Gel du cerveau ! Heureusement que je n'en ai pas !")
	await client(Cast.VOLEUR, "Haut les mains ! La caisse ! Ou au moins 15 €, je ne suis pas un monstre !")
	await goal("voleur", "Donne-lui 15 €... ou lance-lui des trucs dessus jusqu'à ce qu'il parte !", func(): return _cash() >= 15 or robot.hits >= 2, "canard")
	var brave := robot.hits >= 2
	for x in zone.items():
		if x.def.extra.has("valeur"):
			robot.take(x)
	await pause(0.7)
	await bye("AÏE ! C'est le quartier le plus violent du monde !" if brave else "Merci ! Bonne journée ! Dites rien à maman !")
	await client(Cast.POLICE, "Police. On a signalé un vol. J'aurais besoin... d'un donut. Pour l'enquête.")
	await want("donut", "Donne un donut au policier. C'est une pièce à conviction.", func(x): return x.kind == "donut", "donut")
	await bye("L'enquête est résolue. Délicieuse.")

func _cash() -> int:
	var s := 0
	for x in zone.items():
		if x.pin_owner == null:
			s += int(x.def.extra.get("valeur", 0))
	return s

func order() -> void:
	var m: Array = [
		["Une glace ! Il fait 400 degrés dans mon processeur.", "Donne une glace.", func(x): return x.kind == "glace"],
		["Granita verte !", "Gobelet + bouton vert.", func(x): return x.kind == "gobelet" and x.tags.has("vert")],
		["Un hot-dog moutarde, sans ketchup !", "Pain, saucisse, moutarde seulement.", func(x): return x.kind == "painhd" and x.has_all(["saucisse", "moutarde"]) and not x.has("ketchup")],
		["Un sac surprise !", "Un sac avec 4 articles.", func(x): return x.kind == "sac" and x.contents.size() >= 4],
		["Le canard. Pas de questions.", "Donne un canard scanné.", func(x): return x.kind == "canard" and x.tags.has("scanne")]].pick_random()
	await client(Cast.anyone(), m[0])
	await want("extra", m[1], m[2])
	await bye(["Gardez la monnaie. Il n'y en a pas.", "Bip bip, comme on dit chez moi.", "À dans une heure !"].pick_random())
