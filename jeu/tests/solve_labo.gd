extends RefCounted
var bot: Bot
var job: Job

func mat() -> Vector3:
	return job.F(-0.02, 0.0) + Vector3.UP * 0.09

func _brew(list: Array) -> Item:
	for k in list:
		await bot.carry(k, job.pot.global_position + Vector3.UP * 0.3)
		await bot.wait(0.4)
	await bot.poke(job.pot.button)
	await bot.wait(0.7)
	return bot.find("potion")

func verte() -> void:
	await bot.carry(await _brew(["fiole_bleue", "fiole_jaune"]), mat())

func amour() -> void:
	await bot.carry(await _brew(["fiole_rouge", "fiole_jaune", "ver"]), mat())

func violette() -> void:
	await bot.carry(await _brew(["fiole_rouge", "fiole_bleue", "piment"]), mat())

func boire() -> void:
	await bot.grab(await _brew(["fiole_rouge"]))
	await bot.put(Game.player.mouth(), false)
	await bot.wait(0.8)
	bot.drop()

func monstre() -> void:
	for p in job.monster.parts:
		if not is_instance_valid(p.item):
			await bot.carry(p.kinds[0], p.global_position)

func foudre() -> void:
	await bot.pull(job.bolt)

func nourrir() -> void:
	await bot.carry("donut", mat())
