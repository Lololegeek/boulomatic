extends RefCounted
var bot: Bot
var job: Job

func at(p: Vector3, y := 0.06) -> Vector3:
	return p + Vector3.UP * y

func pan(i: int) -> Vector3:
	return job.stove.zones[i].global_position

func mat() -> Vector3:
	return job.F(0, -0.02)

func sonnette() -> void:
	await bot.poke(job.bell)

func oeuf() -> void:
	if not job.stove.burners[0].on:
		await bot.poke(job.stove.burners[0])
	await bot.carry("oeuf", pan(0))
	await bot.wait(6.5)
	await bot.carry("oeuf_plat", at(mat()))

func _slice() -> void:
	if Items.nearest("tomate_t", Vector3.ZERO):
		return
	await bot.carry("tomate", at(job.F(0.86, 0.1), 0.07))
	await bot.grab("couteau")
	var t: Item = Item.all.filter(func(x): return x.kind == "tomate" and x.pin_owner == null)[0]
	await bot.aim(t.global_position + Vector3.UP * 0.12, 0.08)
	await bot.aim(t.global_position, 0.08)
	await bot.move(bot.frame.origin + Vector3.UP * 0.3)
	await bot.put(at(job.F(1.16, 0.08), 0.05))

func sandwich() -> void:
	await _slice()
	await bot.carry("assiette", at(mat(), 0.03))
	for k in ["pain", "fromage", "tomate_t", "pain"]:
		await bot.carry(k, at(mat(), 0.12))

func _soup(list: Array) -> void:
	for k in list:
		await bot.carry(k, job.pot.global_position + Vector3.UP * 0.3)
		await bot.wait(0.4)
	await bot.poke(job.pot.button)
	await bot.wait(0.6)

func soupe() -> void:
	await _soup(["carotte", "salade", "tomate"])
	await bot.carry("soupe", at(mat()))

func steak() -> void:
	if not job.stove.burners[1].on:
		await bot.poke(job.stove.burners[1])
	await bot.carry("steak", pan(1))
	await bot.wait(17.0)
	await bot.carry(Item.all.filter(func(x): return x.kind == "steak" and x.burnt())[0], at(mat()))

func gateau() -> void:
	await bot.carry("gateau", at(mat(), 0.05))
	for i in 3:
		await bot.carry("bougie", at(mat(), 0.17))

func toast() -> void:
	await bot.carry("pain", job.toaster.slots[0].global_position)
	await bot.pull(job.toaster.lever)
	await bot.wait(4.5)
	await bot.carry("assiette", at(mat(), 0.03))
	var t := Item.all.filter(func(x): return x.kind == "pain" and x.heat >= 1.0)
	if t.size() > 0:
		await bot.carry(t[0], at(mat(), 0.09))
	await bot.carry("piment", at(mat(), 0.13))

func manger() -> void:
	await bot.grab("banane")
	await bot.put(Game.player.mouth(), false)
	await bot.wait(2.0)
