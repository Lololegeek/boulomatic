extends Job
# Laboratoire de science approximative.
var pot: Cauldron
var monster: Monster
var bolt: Lever

func _init() -> void:
	id = "labo"
	total = 7

func music() -> String:
	return "labo"

func build() -> void:
	Room.make(self, Color("a9c7a0"), Color("5b5d86"), Color("7a62b8"), Pal.GREEN)
	pot = Cauldron.make(self, F(-0.72, -0.02), "potion", Pal.PURPLE)
	delivery(F(-0.02, 0.0))
	monster = Monster.new()
	monster.position = F(0.6, -0.06)
	add_child(monster)
	bolt = Lever.make(self, F(1.08, 0.02) + Vector3.UP * 0.02, Pal.YELLOW, Vector3.ZERO, true, 0.2)
	var l := Fonts.label("FOUDRE", 0.04, Pal.ORANGE, Fonts.TITLE)
	l.position = F(1.08, 0.12) + Vector3.UP * 0.005
	l.rotation_degrees.x = -90
	add_child(l)
	stock([["fiole_rouge", L(-0.3, 0.16)], ["fiole_rouge", L(-0.3, 0.04)], ["fiole_bleue", L(-0.14, 0.16)], ["fiole_bleue", L(-0.14, 0.04)], ["fiole_jaune", L(0.02, 0.16)], ["fiole_jaune", L(0.02, 0.04)], ["ver", L(0.18, 0.14)], ["champignon", L(0.32, 0.14)], ["piment", L(0.46, 0.14)], ["fromage", L(0.62, 0.12)]])
	stock([["oeil", R(-0.3, -0.18)], ["oeil", R(-0.18, -0.18)], ["cerveau", R(0.02, -0.14)], ["bras", R(0.22, -0.14), 90], ["donut", R(0.42, -0.16)], ["poulpe", R(0.6, -0.16)], ["canard", R(0.78, -0.16), -90]])

static func _mix(x: Item, need: Array, ban: Array = []) -> bool:
	return x.kind == "potion" and need.all(func(k): return x.tags.has(k)) and not ban.any(func(k): return x.tags.has(k))

func play() -> void:
	await client(Cast.DOC, "Collègue ! Il me faut une potion VERTE. Bleu et jaune, comme en maternelle.")
	await want("verte", "Jette une fiole bleue et une fiole jaune dans le chaudron, puis TOUILLE.", func(x): return _mix(x, ["fiole_bleue", "fiole_jaune"], ["fiole_rouge"]), "fiole_bleue")
	await bye("Elle guérit le hoquet et provoque la polka.")
	await client(Cast.MAMIE, "Une potion d'amour, ORANGE, avec un ver de terre dedans. Pour l'aspirateur du troisième.")
	await want("amour", "Fiole rouge + fiole jaune + un ver, puis TOUILLE.", func(x): return _mix(x, ["fiole_rouge", "fiole_jaune", "ver"]), "ver")
	await bye("Il va tomber dans le sac !")
	await client(Cast.ROCK, "Un truc VIOLET qui pique la langue. Genre VRAIMENT.")
	await want("violette", "Fiole rouge + fiole bleue + piment, puis TOUILLE.", func(x): return _mix(x, ["fiole_rouge", "fiole_bleue", "piment"]), "piment")
	await bye("JE VOIS LES SONS !")
	await client(Cast.DOC, "Test clinique sur un volontaire. C'est toi, le volontaire.")
	await goal("boire", "Fabrique une potion et bois-la. Que peut-il arriver ?", func(): return eaten.has("potion"), "fiole_rouge")
	for h in Hand.both:
		h.giant = true
	Sfx.play("wouh", Vector3(0, 1.4, -0.5))
	robot.say("Fascinant ! Tes mains ont doublé. Note : ne pas vendre en pharmacie.")
	await pause(4.0)
	robot.say("Dernière chose. Ce monsieur est en pièces détachées. Monte-le.")
	await goal("monstre", "Mets 2 yeux, un cerveau et un bras au monstre.", func(): return monster.missing() == 0, "cerveau")
	await goal("foudre", "Tire le levier de la FOUDRE !", func(): return bolt.on, bolt)
	Sfx.play("foudre", monster.global_position)
	Puff.make(self, monster.global_position + Vector3.UP * 0.3, Pal.YELLOW, 24, 0.08, 1.2)
	monster.wake()
	await pause(1.0)
	robot.say("IL EST VIVANT ! Et il danse mieux que moi !")
	Game.apply_options()
	await goal("nourrir", "Il a faim. Pose un donut sur le tapis.", func(): return zone.items().any(func(x): return x.kind == "donut" and x.pin_owner == null), "donut")
	await bye("Appelons-le Jean-Michel.")

func order() -> void:
	var m: Array = [
		["Une potion au fromage !", "N'importe quelle potion avec du fromage.", func(x): return _mix(x, ["fromage"])],
		["De l'essence de poulpe !", "Une potion avec un poulpe dedans.", func(x): return _mix(x, ["poulpe"])],
		["Verte, avec un œil dedans !", "Bleu + jaune + un œil.", func(x): return _mix(x, ["fiole_bleue", "fiole_jaune", "oeil"])],
		["Quatre ingrédients. Impressionne-moi.", "Une potion d'au moins 4 ingrédients.", func(x): return x.kind == "potion" and x.tags.recette.size() >= 4]].pick_random()
	await client(Cast.anyone(), m[0])
	await want("extra", m[1], m[2])
	await bye(["Glouglou !", "Je me sens... cube.", "La science avance ! Dans quel sens, on ne sait pas."].pick_random())
