extends RefCounted
var bot: Bot
var job: Job

func mat(y := 0.08) -> Vector3:
	return job.F(0.08, 0.0) + Vector3.UP * y

func patate() -> void:
	await bot.carry("patate", job.press.slot.global_position)
	await bot.pull(job.press.lever)

func _fry(kinds: Array) -> void:
	for k in kinds:
		await bot.carry(k, job.fryer.zone.global_position)
	await bot.pull(job.fryer.lever)
	await bot.wait(5.6)
	await bot.push(job.fryer.lever)
	await bot.wait(0.7)

func _done(k: String) -> Item:
	var l := Item.all.filter(func(x): return x.kind == k and x.cooked() and x.host == null)
	return l[0] if l.size() > 0 else null

func _sauce(k: String, x: float) -> void:
	await bot.grab(k)
	await bot.put(mat(0.3) + Vector3(0, 0, 0.08), false)
	bot.use_v = 1.0
	await bot.wait(0.4)
	await bot.put(job.F(x, 0.06) + Vector3.UP * 0.12)

func frites() -> void:
	await _fry(["frites"])
	await bot.carry("cornet", mat())
	await bot.carry(_done("frites"), mat(0.18))

func mayo() -> void:
	await _fry(["frites"])
	await bot.carry("cornet", mat() + Vector3(0.0, 0, 0))
	await _sauce("mayo", 0.62)
	await bot.carry(_done("frites"), mat(0.18))

func fricadelle() -> void:
	await _fry(["fricadelle"])
	await bot.carry(_done("fricadelle"), mat(0.05))

func menthe() -> void:
	await bot.carry("gobelet", job.drinks.to_global(Vector3(0, 0.1, 0.04)))
	await bot.poke(job.drinks.button("menthe"))
	await bot.wait(1.6)
	await bot.carry(Item.all.filter(func(x): return x.kind == "gobelet" and x.tags.has("menthe"))[0], mat())

func dessert() -> void:
	await bot.carry("glace", mat())

func totale() -> void:
	await _fry(["frites", "fricadelle"])
	await bot.carry("cornet", mat())
	await _sauce("ketchup", 0.72)
	await _sauce("moutarde", 0.82)
	await bot.carry(_done("frites"), mat(0.18))
	await bot.carry(_done("fricadelle"), mat(0.18))
