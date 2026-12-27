class_name Computer
extends Machine
# L'ordinateur de bureau : tape n'importe quoi, ça écrit un chef-d'œuvre.
signal sent
var power: PushButton
var screen: Label3D
var glass: MeshInstance3D
var script_text := "Objet : urgent. Bonjour, suite à ma sieste, merci de bien vouloir travailler à ma place. Cordialement, un humain."
var typed := 0
var sent_count := 0
var _was := {}
const W := 0.4

func _ready() -> void:
	var m := MeshKit.new()
	m.box(Vector3(0.46, 0.34, 0.12), Vector3(0, 0.25, -0.12), Color("e9dfc8"), 0.03)
	m.box(Vector3(0.36, 0.24, 0.16), Vector3(0, 0.25, -0.19), Color("d8ccb2"), 0.04)
	m.box(Vector3(0.2, 0.08, 0.16), Vector3(0, 0.04, -0.13), Color("d8ccb2"), 0.02)
	m.box(Vector3(W, 0.03, 0.16), Vector3(0, 0.015, 0.1), Color("e9dfc8"), 0.01)
	for r in 4:
		for c in 10:
			m.box(Vector3(0.03, 0.016, 0.028), Vector3((c - 4.5) * 0.037, 0.034, 0.045 + r * 0.035), [Pal.WHITE, Pal.CREAM][(r + c) % 2] if r < 3 or c != 9 else Pal.GREEN, 0.005)
	add_child(m.node())
	glass = MeshKit.new().box(Vector3(0.39, 0.27, 0.01), Vector3(0, 0.255, -0.058), Pal.INK, 0.01).node(false)
	add_child(glass)
	solid(Vector3(0.46, 0.42, 0.2), Vector3(0, 0.21, -0.16))
	solid(Vector3(W, 0.03, 0.16), Vector3(0, 0.015, 0.1))
	screen = Fonts.label("", 0.024, Pal.LIME, Fonts.TEXT, 0.35)
	screen.position = Vector3(0, 0.255, -0.051)
	add_child(screen)
	power = PushButton.make(self, Vector3(0.29, 0.0, -0.03), Pal.GREEN, "ON", 0.03, Vector3.ZERO, true)
	power.pressed.connect(func(): screen.text = "Bienvenue, HUMAIN.\nTape un e-mail !" if power.on else ""; typed = 0; Sfx.play("ding", global_position))

func _physics_process(_dt: float) -> void:
	if not power.on:
		return
	var i := 0
	for p in Hand.pokes:
		var l := to_local(p)
		var down := absf(l.x) < W / 2 and absf(l.z - 0.1) < 0.09 and l.y < 0.056 and l.y > -0.03
		if down and not _was.get(i, false):
			type(l)
		_was[i] = down
		i += 1

func type(l := Vector3.ZERO) -> void:
	Sfx.play("touche", global_position, 0.8, randf_range(0.9, 1.15))
	if typed >= script_text.length():
		if sent_count == 0 or typed > 0:
			sent_count += 1
			typed = 0
			screen.text = "E-mail envoyé à\nTOUTE L'ENTREPRISE."
			Sfx.play("wouh", global_position)
			sent.emit()
		return
	typed = mini(typed + 14, script_text.length())
	screen.text = script_text.left(typed) + ("_" if typed < script_text.length() else "\n[ encore une touche = envoyer ]")
	for h in Hand.both:
		if h.pose.valid and to_local(h.pose.tip()).distance_to(l) < 0.05:
			h.tap()
