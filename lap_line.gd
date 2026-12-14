extends Area3D

func _on_body_entered(body: Node) -> void:

	var car: Node = body

	while car != null and not (car is CarController):
		car = car.get_parent()

	if car == null:
		return

	if Modes.mode.to_lower() == "normal race":

		NormalRaceManager.register_lap(car)

	elif Modes.mode == "Duel":

		DuelManager.register_lap(car)

	elif Modes.mode == "Cop Chase":

		get_tree().current_scene.cop_chase_finish_lap(car)
