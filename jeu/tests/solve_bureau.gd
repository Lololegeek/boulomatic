extends RefCounted
var bot: Bot
var job: Job

func mat() -> Vector3:
	return job.F(0.2, 0.02) + Vector3.UP * 0.07

func allumer() -> void:
	await bot.poke(job.pc.power)

func mail() -> void:
	for i in 14:
		await bot._poke_at(job.pc.to_global(Vector3(randf_range(-0.15, 0.15), 0.01, 0.1)), Vector3.UP)
		if job.pc.sent_count > 0:
			return

func cafe() -> void:
	await bot.carry("tasse", job.coffee.to_global(Vector3(0, 0.08, 0.04)))
	await bot.poke(job.coffee.button("cafe"))
	await bot.wait(1.5)
	await bot.carry(Item.all.filter(func(x): return x.kind == "tasse" and x.tags.has("cafe"))[0], mat())

func tampons() -> void:
	for d in Item.all.filter(func(x): return x.kind == "dossier"):
		await bot.carry(d, job.F(-0.02 + randf_range(-0.01, 0.01), 0.1) + Vector3.UP * 0.05)
		await bot.grab("tampon_oui")
		await bot.put(d.global_position + Vector3.UP * 0.14, false)
		await bot.move(bot.frame.origin + Vector3.DOWN * 0.09, bot.frame.basis, 0.8)
		await bot.wait(0.2)
		await bot.put(job.F(0.5, 0.18) + Vector3.UP * 0.1)
		await bot.carry(d, job.F(0.36, -0.1) + Vector3.UP * 0.1)

func telephone() -> void:
	await bot.grab(job.phone.handset)
	await bot.put(Game.player.camera.global_position + Vector3(0.14, -0.04, -0.05), false)
	await bot.wait(0.4)
	await bot.put(job.phone.cradle.global_position)

func copie() -> void:
	await bot.carry("donut", job.copier.to_global(Vector3(0, 0.2, -0.02)))
	await bot.poke(job.copier.button)
	await bot.wait(2.0)
	await bot.carry(Item.all.filter(func(x): return x.kind == "donut" and x.tags.has("copie"))[0], mat())

func broyer() -> void:
	for d in Item.all.filter(func(x): return x.kind == "compromettant"):
		await bot.carry(d, job.shredder.to_global(Vector3(0, 0.27, 0)))
		await bot.wait(0.3)

func paniers() -> void:
	for i in 3:
		await bot.grab("boulette")
		await bot.put(job.basket.to_global(Vector3(0, 0.34, 0)))
		await bot.wait(0.4)
