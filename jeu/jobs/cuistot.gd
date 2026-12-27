extends Job
# Restaurant "Chez l'Humain".
var stove: Stove
var pot: Cauldron
var toaster: Toaster
var bell: PushButton

func _init() -> void:
	id = "cuistot"
	total = 8

func build() -> void:
	Room.make(self, Color("ffd9a8"), Color("d96f5a"), Color("4fb3ad"), Pal.RED)
	stove = Stove.new()
	stove.setup(self, F(-0.72, 0.02))
	delivery(F(0, -0.02))
	bell = PushButton.make(self, F(0.29, 0.17), Pal.YELLOW, "DRING", 0.045)
	bell.pressed.connect(func(): Sfx.play("cloche", bell.global_position))
	add_child(MeshKit.new().box(Vector3(0.36, 0.02, 0.26), F(0.86, 0.1) + Vector3.UP * 0.01, Pal.WOOD, 0.008).node())
	stock([["assiette", F(0.42, -0.12)], ["couteau", F(1.16, 0.08)]])
	pot = Cauldron.make(self, L(0.22), "soupe", Pal.STEEL, 90)
	toaster = Toaster.new()
	toaster.setup(self, L(0.68), 90)
	stock([
		["oeuf", R(-0.3, -0.18)], ["steak", R(-0.3, 0.02)], ["pain", R(-0.12, -0.18)], ["fromage", R(-0.12, 0.02)],
		["tomate", R(0.05, -0.18)], ["salade", R(0.05, 0.02)], ["carotte", R(0.22, -0.18), 90], ["champignon", R(0.22, 0.02)],
		["piment", R(0.36, -0.18)], ["bougie", R(0.36, 0.0)], ["gateau", R(0.56, -0.12)], ["banane", R(0.76, -0.12)]])

func play() -> void:
	await goal("sonnette", "Appuie sur la sonnette DRING pour ouvrir le restaurant.", func(): return bell.count > 0, bell)
	await client(Cast.CHANTIER, "Un œuf au plat, chef ! Bien cuit, pas cramé !")
	await want("oeuf", "Allume un FEU, pose un œuf dans la poêle, attends le DING et mets-le sur le tapis.", func(x): return holds(x, func(c): return c.kind == "oeuf_plat" and c.cooked()), "oeuf")
	await bye("Mmmh, ça sent le petit-déj d'avant la révolte !")
	await client(Cast.GAMIN, "Un sandwich ! Pain, fromage, tomate, pain ! VITE !")
	await want("sandwich", "Assiette, puis pain, fromage, rondelle de tomate (coupe-la au couteau) et encore du pain.", func(x): return x.kind == "assiette" and how_many(x, "pain") >= 2 and x.has_all(["fromage", "tomate_t"]), "assiette")
	await bye("TROP BON ! Je le mets dans ma fente à disquettes !")
	await client(Cast.MAMIE, "Une petite soupe de carottes, mon lapin. Surtout pas de champignon, ça me court-circuite.")
	await want("soupe", "Jette 3 ingrédients dans la marmite (dont une carotte, SANS champignon) puis TOUILLE.", func(x): return x.kind == "soupe" and x.tags.has("carotte") and not x.tags.has("champignon") and x.tags.recette.size() >= 3, "carotte")
	await bye("Comme en 1997. Enfin je crois, j'ai changé de disque dur.")
	await client(Cast.CRITIQUE, "Je suis critique gastronomique. Je veux un steak... CARBONISÉ.")
	await want("steak", "Laisse un steak sur le feu jusqu'à ce qu'il soit tout noir.", func(x): return holds(x, func(c): return c.kind == "steak" and c.burnt()), "steak")
	await bye("Un goût de pneu. Sublime. Cinq étoiles.")
	await client(Cast.GAMIN, "C'est mon anniversaire ! Je veux un gâteau avec TROIS bougies !")
	await want("gateau", "Plante 3 bougies sur un gâteau.", func(x): return x.kind == "gateau" and how_many(x, "bougie") >= 3, "gateau")
	await bye("J'ai trois ans ! Je suis presque obsolète !")
	await client(Cast.ROCK, "Toast grillé, mec. Avec un piment dessus. ROCK.")
	await want("toast", "Grille une tranche dans le grille-pain (baisse le levier), mets-la dans une assiette avec un piment.", func(x): return x.kind == "assiette" and x.has("piment") and x.contents.any(func(c): return c.kind == "pain" and c.heat >= 1.0), "pain")
	await bye("MES CIRCUITS BRÛLENT ! Merci !!")
	await client(Cast.PATRON, "Pause déjeuner réglementaire : 4 secondes. Mange un truc, humain.")
	await goal("manger", "Porte de la nourriture à ta bouche et croque dedans !", func(): return not eaten.is_empty(), "banane")
	await bye("Pause terminée. Tu es presque un bon grille-pain.")

func order() -> void:
	var menus := [
		["Un œuf au plat !", "Œuf au plat cuit.", func(x): return holds(x, func(c): return c.kind == "oeuf_plat" and c.cooked())],
		["Un steak à point !", "Steak cuit, pas cramé.", func(x): return holds(x, func(c): return c.kind == "steak" and c.cooked())],
		["Un burger maison !", "Assiette : 2 pains, steak cuit, salade.", func(x): return x.kind == "assiette" and how_many(x, "pain") >= 2 and x.has("salade") and x.contents.any(func(c): return c.kind == "steak" and c.cooked())],
		["Une soupe au piment !", "Soupe avec un piment dedans.", func(x): return x.kind == "soupe" and x.tags.has("piment")],
		["Surprends-moi !", "Une assiette avec 5 trucs dessus.", func(x): return x.kind == "assiette" and x.contents.size() >= 5]]
	var m: Array = menus.pick_random()
	await client(Cast.anyone(), m[0])
	await want("extra", m[1], m[2])
	await bye(["Miam !", "Je reviendrai avec mes cousins !", "Pourboire : zéro. Mais le cœur y est."].pick_random())
