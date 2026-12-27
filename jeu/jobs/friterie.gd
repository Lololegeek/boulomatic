extends Job
# Baraque à frites "Au Bon Gras".
var fryer: Fryer
var press: PotatoPress
var drinks: DrinkMachine

func _init() -> void:
	id = "friterie"
	total = 7

func build() -> void:
	Room.make(self, Color("ffe08a"), Color("e07a4a"), Color("e8524a"), Pal.YELLOW)
	press = PotatoPress.new()
	press.setup(self, F(-1.05, 0.08))
	fryer = Fryer.new()
	fryer.setup(self, F(-0.6, 0.0))
	delivery(F(0.08, 0.0))
	stock([["cornet", F(0.4, -0.1)], ["cornet", F(0.4, 0.06)], ["mayo", F(0.62, 0.06)], ["ketchup", F(0.72, 0.06)], ["moutarde", F(0.82, 0.06)], ["assiette", F(1.08, 0.0)]])
	stock([["patate", L(-0.3, 0.16)], ["patate", L(-0.3, 0.04)], ["patate", L(-0.18, 0.16)], ["frites", L(0.0, 0.14)], ["frites", L(0.0, 0.0)], ["fricadelle", L(0.18, 0.14)], ["saucisse", L(0.3, 0.14)], ["painhd", L(0.46, 0.14)]])
	drinks = DrinkMachine.make(self, R(-0.1, 0.05), "SIROPS", "gobelet", {"fraise": Pal.RED, "menthe": Pal.GREEN, "citron": Pal.YELLOW}, Pal.ORANGE, -90)
	stock([["gobelet", R(0.16, -0.16)], ["gobelet", R(0.16, -0.04)], ["glace", R(0.34, -0.16)], ["donut", R(0.5, -0.16)], ["piment", R(0.64, -0.16)]])

static func _fries(x: Item) -> bool:
	return x.kind == "cornet" and x.contents.any(func(c): return c.kind == "frites" and c.cooked())

func play() -> void:
	await goal("patate", "Cale une patate dans le coupe-frites et tire le levier orange.", func(): return Item.all.any(func(x): return x.kind == "frites" and x.pin_owner == null), "patate")
	await client(Cast.CHANTIER, "Une frite ! Une grande ! Une VRAIE !")
	await want("frites", "Frites dans le panier, baisse le levier jaune, attends le DING, remonte-le, et mets-les dans un cornet.", _fries, "frites")
	await bye("Croustillant dehors, brûlant dedans. Comme moi.")
	await client(Cast.MAMIE, "Une frite mayo, mon grand. Double mayo. Triple. Ne me juge pas.")
	await want("mayo", "Un cornet de frites cuites avec de la mayo.", func(x): return _fries(x) and x.has("mayo"), "cornet")
	await bye("Mon médecin est un aspirateur, il n'y connaît rien.")
	await client(Cast.GAMIN, "Une fricadelle ! C'est quoi dedans ? Non, ne me dis pas !")
	await want("fricadelle", "Fais frire une fricadelle et sers-la.", func(x): return holds(x, func(c): return c.kind == "fricadelle" and c.cooked()), "fricadelle")
	await bye("Le mystère est délicieux !")
	await client(Cast.STAR, "Moi je suis au régime. Juste un sirop de menthe. Et un donut. Et une glace.")
	await want("menthe", "Un gobelet de sirop de menthe (bouton vert).", func(x): return x.kind == "gobelet" and x.tags.has("menthe"), "gobelet")
	await want("dessert", "Et une glace, parce que le régime est mental.", func(x): return x.kind == "glace", "glace")
	await bye("Zéro calorie si on mange debout.")
	await client(Cast.CRITIQUE, "La TOTALE : frites, fricadelle, ketchup et moutarde. Dans UN SEUL cornet.")
	await want("totale", "Un cornet avec frites cuites, fricadelle cuite, ketchup et moutarde.", func(x): return _fries(x) and x.contents.any(func(c): return c.kind == "fricadelle" and c.cooked()) and x.has_all(["ketchup", "moutarde"]), "cornet")
	await bye("Je pleure de l'huile. Un chef-d'œuvre.")

func order() -> void:
	var m: Array = [
		["Frite ketchup !", "Cornet de frites cuites + ketchup.", func(x): return _fries(x) and x.has("ketchup")],
		["Un hot-dog frit !", "Saucisse cuite dans un pain.", func(x): return x.kind == "painhd" and x.contents.any(func(c): return c.kind == "saucisse" and c.cooked())],
		["Un sirop de fraise !", "Gobelet + bouton rouge.", func(x): return x.kind == "gobelet" and x.tags.has("fraise")],
		["Une frite... noire. Ne pose pas de question.", "Cornet de frites complètement cramées.", func(x): return x.kind == "cornet" and x.contents.any(func(c): return c.kind == "frites" and c.burnt())]].pick_random()
	await client(Cast.anyone(), m[0])
	await want("extra", m[1], m[2])
	await bye(["Et une serviette ! Non ? Tant pis.", "Le bonheur, c'est gras.", "Je reviens dans dix minutes."].pick_random())
