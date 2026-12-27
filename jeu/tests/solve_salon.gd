extends RefCounted
var bot: Bot
var job: Job

func head() -> Vector3:
	return job.hair.global_position

func _around(ahead: float, r: float, shift := 0.0, rounds := 2) -> void:
	bot.use_v = 1.0
	for k in rounds:
		for i in 12:
			var a := TAU * i / 12.0
			var y: float = [0.05, 0.17][k % 2]
			var out := Vector3(sin(a), 0, cos(a))
			await bot.aim(head() + out * r + Vector3.UP * y, ahead, -out + Vector3.DOWN * 0.15, shift)
	await bot.aim(head() + Vector3(0, 0.25, 0.05), ahead, Vector3(0, -0.75, -0.6), shift)
	await bot.wait(0.3)
	bot.use_v = 0.0

func _back() -> void:
	await bot.move(Vector3(0, 1.5, -0.1))
	bot.drop()
	await bot.wait(0.3)

func tondre() -> void:
	await bot.grab("tondeuse")
	await _around(0.09, 0.22)
	await _back()

func teindre() -> void:
	await bot.grab("bombe_bleue")
	await _around(0.24, 0.2, 0.07)
	await _back()

func brushing() -> void:
	await bot.grab("seche")
	await bot.aim(head() + Vector3(0, 0.1, 0.1), 0.3)
	bot.use_v = 1.0
	await bot.wait(1.5)
	bot.use_v = 0.0
	await _back()

func moustache() -> void:
	await bot.carry("moustache", job.hair.lip.global_position + Vector3(0, 0, 0.03))

func chapeau() -> void:
	await bot.carry("chapeau", job.hair.top.global_position)

func dorer() -> void:
	await bot.grab("bombe_or")
	await _around(0.24, 0.2, 0.07)
	await _back()

func couronne() -> void:
	await bot.carry("couronne", job.hair.top.global_position)
