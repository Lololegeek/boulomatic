extends RefCounted
var bot: Bot
var job: Job

func reflexes() -> void:
	await bot.grab("marteau")
	for i in 3:
		await bot.aim(job.patient.foot.global_position + Vector3.UP * 0.22, 0.09)
		await bot.aim(job.patient.foot.global_position + Vector3.UP * 0.04, 0.09)
		await bot.wait(0.4)
	await bot.move(Vector3(0, 1.4, -0.1))
	await bot.put(job.L(-0.28, 0.14) + Vector3.UP * 0.12)

func temperature() -> void:
	await bot.grab("thermometre")
	await bot.aim(job.patient.mouth.global_position, 0.07)
	await bot.wait(0.4)
	await bot.move(Vector3(0, 1.4, -0.1))
	bot.drop()

func piqure() -> void:
	await bot.grab("seringue")
	await bot.aim(job.patient.to_global(Vector3(0.05, 0.2, 0.34)), 0.05)
	bot.use_v = 1.0
	await bot.wait(1.4)
	bot.use_v = 0.0
	await bot.move(Vector3(0, 1.4, -0.1))
	bot.drop()

func ouvrir() -> void:
	await bot.poke(job.patient.button)
	await bot.wait(0.6)

func vider() -> void:
	for z in job.patient.junk:
		if is_instance_valid(z.item):
			await bot.grab(z.item)
			await bot.put(job.bin.to_global(Vector3(0, 0.36, 0)))
			await bot.wait(0.4)

func coeur() -> void:
	await bot.grab(job.patient.heart.item)
	await bot.put(Vector3(0.3, 0.5, 0.2))
	await bot.carry("coeur", job.patient.heart.global_position)

func fermer() -> void:
	if job.patient.open:
		await bot.poke(job.patient.button)
	for w in job.patient.wounds:
		if not is_instance_valid(w.item):
			await bot.carry("pansement", w.global_position + Vector3.UP * 0.02)

func fruit() -> void:
	await bot.grab("banane")
	await bot.put(Game.player.mouth(), false)
	await bot.wait(2.0)
