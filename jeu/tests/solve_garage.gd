extends RefCounted
var bot: Bot
var job: Job

func floor_() -> Vector3:
	return Vector3(0.3, 0.35, 0.1)

func roue() -> void:
	await bot.grab(job.car.wheel.item)
	await bot.put(floor_())
	await bot.carry("roue", job.car.wheel.global_position)

func capot() -> void:
	if not job.car.hood_open:
		await bot.poke(job.car.hatch)
	await bot.wait(0.6)

func ouvrir() -> void:
	await capot()

func batterie() -> void:
	await bot.grab(job.car.battery.item)
	await bot.put(floor_())
	await bot.carry("batterie", job.car.battery.global_position)

func poulpe() -> void:
	await bot.grab(job.car.engine.item)
	await bot.put(job.L(0.62, 0.06) + Vector3.UP * 0.1)

func huile() -> void:
	await bot.grab("huile")
	await bot.put(job.car.gauge.global_position + Vector3(0, 0.2, 0.08), false)
	bot.use_v = 1.0
	await bot.wait(3.0)
	await bot.put(job.L(0.32, 0.12) + Vector3.UP * 0.12)

func peinture() -> void:
	await bot.grab("bombe_rose")
	await bot.aim(job.car.global_position + Vector3(0.1, 0.6, 0.3), 0.3, Vector3.FORWARD, 0.07)
	bot.use_v = 1.0
	await bot.wait(5.0)
	bot.use_v = 0.0
	await bot.move(Vector3(0, 1.2, 0))
	await bot.put(job.L(-0.18, 0.2) + Vector3.UP * 0.15)

func deco() -> void:
	await bot.grab(job.car.wheel.item)
	await bot.put(floor_())
	await bot.carry("roue_or", job.car.wheel.global_position)
	var i := 0
	for k in ["canard", "donut", "antenne"]:
		await bot.carry(k, job.car.roof[i].global_position)
		i += 1
