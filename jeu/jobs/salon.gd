extends Job
# Salon "Tif'Hommage".
var hair: Hairdo

func _init() -> void:
	id = "salon"
	total = 7

func music() -> String:
	return "salon"

func build() -> void:
	Room.make(self, Color("ffd0dc"), Color("9a86c9"), Color("fff0e2"), Color("ff6fb0"), false)
	var m := MeshKit.new()
	m.cyl(0.24, 0.05, Vector3(0, 0.03, -0.92), Pal.STEEL, 0.015)
	m.cyl(0.05, 0.2, Vector3(0, 0.12, -0.92), Pal.GREY)
	m.box(Vector3(0.62, 0.62, 0.08), Vector3(0, 0.62, -1.27), Color("e0457b"), 0.035)
	add_child(m.node())
	stock([["tondeuse", L(-0.26, 0.12), 90], ["seche", L(-0.02, 0.1), 90], ["bombe_rose", L(0.18, 0.16)], ["bombe_bleue", L(0.28, 0.16)], ["bombe_verte", L(0.38, 0.16)], ["bombe_or", L(0.48, 0.16)], ["bombe_rouge", L(0.58, 0.16)]])
	stock([["moustache", R(-0.28, -0.16), -90], ["chapeau", R(-0.08, -0.12)], ["couronne", R(0.18, -0.12)], ["canard", R(0.38, -0.16), -90], ["gateau", R(0.58, -0.12)], ["donut", R(0.76, -0.16)]])

func _sit(look: Dictionary, line: String, length: float, tone: Color) -> void:
	var l := look.duplicate()
	l["chapeau"] = ""
	robot = Robot.make(self, l)
	hair = Hairdo.new()
	hair.position = Vector3(0, 1.27, -0.01)
	robot.body.add_child(hair)
	hair.reset(length, tone)
	robot.bubble.zoom = 0.62
	robot.bubble.position.y = 1.8
	await robot.enter(0.0, -1.7)
	var tw := create_tween()
	tw.tween_property(robot, "position", Vector3(0, -0.28, -0.9), 0.6).set_trans(Tween.TRANS_BACK)
	await tw.finished
	robot.say(line)
	await pause(1.0)

func _up(line: String) -> void:
	robot.say(line)
	robot.happy()
	await pause(2.4)
	for z in [hair.top, hair.lip]:
		if is_instance_valid(z.item):
			z.item.tags["fixe"] = true
	var tw := create_tween()
	tw.tween_property(robot, "position", Vector3(0, 0, -1.7), 0.5)
	await tw.finished
	await robot._roll(3.2)
	for z in [hair.top, hair.lip]:
		if is_instance_valid(z.item):
			z.item.queue_free()
	robot.queue_free()
	robot = null
	await pause(0.6)

func play() -> void:
	await _sit(Cast.CHANTIER, "La boule à zéro. Mon casque ne rentre plus.", 0.17, Pal.BROWN)
	await goal("tondre", "Prends la tondeuse et rase tout (gâchette, ou main fermée).", func(): return hair.bald() > 0.86, "tondeuse")
	await _up("Aérodynamique ! Je gagne 3 km/h !")
	await _sit(Cast.ROCK, "Je veux être BLEU. Mais bleu FLUO, mec.", 0.2, Color("e8d9a8"))
	await goal("teindre", "Repeins tous ses cheveux avec la bombe bleue. Fais le tour !", func(): return hair.colored(Pal.BLUE) > 0.72, "bombe_bleue")
	robot.say("Et maintenant du VENT ! Comme dans mes clips !")
	await goal("brushing", "Souffle dessus avec le sèche-cheveux.", func(): return hair.wind.length() > 1.0, "seche")
	await _up("Je vais casser une guitare tellement je suis beau.")
	await _sit(Cast.POLICE, "Mission sous couverture. Il me faut une MOUSTACHE.", 0.09, Pal.INK)
	await goal("moustache", "Colle une moustache sous ses yeux.", func(): return is_instance_valid(hair.lip.item), "moustache")
	robot.say("Et un chapeau. Personne ne regarde sous un chapeau.")
	await goal("chapeau", "Pose un truc sur sa tête. Un chapeau, ou autre chose.", func(): return is_instance_valid(hair.top.item), "chapeau")
	await _up("Je ne me reconnais plus. Qui êtes-vous ? Qui suis-je ?")
	await _sit(Cast.STAR, "Gala ce soir. Cheveux DORÉS, couronne, et étonne-moi.", 0.22, Pal.WHITE)
	await goal("dorer", "Repeins ses cheveux en doré.", func(): return hair.colored(Color("ffc21a")) > 0.72, "bombe_or")
	await goal("couronne", "Mets-lui la couronne.", func(): return is_instance_valid(hair.top.item) and hair.top.item.kind == "couronne", "couronne")
	await _up("Je suis une œuvre d'art. Et je mords.")

func order() -> void:
	var tones := {"roses": Color("ff6fb0"), "verts": Pal.GREEN, "rouges": Pal.RED}
	if randf() < 0.35:
		await _sit(Cast.anyone(), "Tout. Enlève TOUT.", 0.2, [Pal.BROWN, Pal.INK, Pal.YELLOW].pick_random())
		await goal("extra", "Tonds tout.", func(): return hair.bald() > 0.86)
	else:
		var n: String = tones.keys().pick_random()
		await _sit(Cast.anyone(), "Des cheveux %s et une moustache !" % n, 0.18, Pal.CREAM)
		await goal("extra", "Cheveux %s + moustache." % n, func(): return hair.colored(tones[n]) > 0.7 and is_instance_valid(hair.lip.item))
	await _up(["Ma mère va hurler.", "Magnifique ! Je crois !", "Je le poste tout de suite."].pick_random())
