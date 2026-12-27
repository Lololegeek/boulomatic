extends Node3D
# Lance les commandes au hasard des heures sup de chaque métier et vérifie qu'elles démarrent sans erreur.
func _ready() -> void:
	add_child(load("res://main.gd").new())
	await _wait(2.0)
	for id in Jobs.LIST:
		var seen := {}
		for k in 7:
			Game.go_job(id)
			await _wait(1.6)
			var j: Job = Game.place
			j.overtime = true
			j.step = 90
			j.goal_id = ""
			j.order()
			for i in 90:
				await _wait(0.1)
				if j.goal_id == "extra":
					break
			seen[j.board.text.text] = j.goal_id
		print(id, " : ", seen.values().count("extra"), "/", seen.size(), " ", seen.keys().size(), " commandes différentes")
	get_tree().quit()
func _wait(s: float) -> void:
	for i in int(s * 72):
		await get_tree().physics_frame
