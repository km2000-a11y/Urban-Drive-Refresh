extends Node

var player_car_path: String = ""

var player_car: CarController = null
var police_cars: Array[CarController] = []
var police_car_paths := [
	"res://Scenes/police_caprice.tscn"
]
var player_spawn: Vector3 = Vector3.ZERO

var hunted_active: bool = false

var total_time: float = 120.0
var time_left: float = 120.0

var player_lap: int = 0
var lap_cooldown: bool = false

var hud: Node = null
var main_scene: Node = null

signal hunted_failed()
signal hunted_completed()
signal time_left_updated(time_left)


func spawn_hunted(scene: Node) -> void:
	hud.set_hunted_mode()
	
	hunted_active = false

	if player_car and player_car.is_inside_tree():
		player_car.queue_free()

	for cop in police_cars:
		if cop and cop.is_inside_tree():
			cop.queue_free()
			cop.set_chase_target(
		player_car
	)


	police_cars.clear()

	await get_tree().process_frame

	var root := scene.get_node(
		TrackName.track_name
	)

	main_scene = scene

	player_spawn = root.get_node(
		"SpawnPoint"
	).global_transform.origin

	# PLAYER

	var player_scene := load(
		player_car_path
	)

	player_car = player_scene.instantiate()

	player_car.is_ai = false

	player_car.global_transform = root.get_node(
		"SpawnPoint"
	).global_transform

	player_car.controls_enabled = false

	player_car.driver_name = "Fugitive"
	player_car.car_name = Cars.selected_car_name

	scene.add_child(player_car)

	_apply_player_color(
		player_car
	)

	await get_tree().process_frame
	await get_tree().process_frame

	if player_car.has_node("Camera3D"):
		player_car.get_node("Camera3D").current = true

	# POLICE

	for i in range(25):

		var scene_path: String = police_car_paths[
			randi() % police_car_paths.size()
		]

		var cop_scene: PackedScene = load(scene_path)

		var cop: CarController = cop_scene.instantiate()

		scene.add_child(cop)

		cop.is_ai = true
		cop.is_police = true
		cop.controls_enabled = false

		cop.driver_name = "Police"

		var spawn_node := root.get_node(
			"AISpawnPoint" + str(
				(i % 4) + 1
			)
		)

		cop.global_transform =spawn_node.global_transform

		police_cars.append(cop)
		police_cars.append(cop)

	await get_tree().process_frame

	var wp_root := scene.find_child(
		"Waypoints",
		true,
		false
	)

	player_car.set_waypoints(
		wp_root
	)

	for cop in police_cars:

		cop.set_waypoints(
			wp_root
		)

		if cop.has_method("set_chase_target"):
			cop.set_chase_target(
				player_car
			)

	player_lap = 0

	time_left = total_time

	hud = scene.get_node(
		"CopChaseHud"
	)

	hud.update_time_left(
		time_left
	)

	RaceResults.clear()

	var all_cars = get_all_race_cars()

	scene.get_node("Start").start_countdown(all_cars)
	force_player_camera()

func on_countdown_finished():

	hunted_active = true

	player_car.controls_enabled = true

	for cop in police_cars:

		cop.controls_enabled = true

		cop.is_ai = true

		cop.set_chase_target(player_car)

	MusicManager.play_race_music()


func update_hunted(delta: float) -> void:

	if not hunted_active:
		return

	time_left -= delta

	if hud:
		hud.update_time_left(
			max(time_left, 0.0)
		)

	time_left_updated.emit(
		time_left
	)

	if time_left <= 0.0:
		_fail_hunted()


func register_lap(body: Node) -> void:

	if not hunted_active:
		return

	var car := body

	while car != null and not (
		car is CarController
	):
		car = car.get_parent()

	if car == null:
		return

	if car != player_car:
		return

	if lap_cooldown:
		return

	player_lap += 1

	lap_cooldown = true

	_start_lap_cooldown()

	if player_lap >= 1:
		_complete_hunted()


func _start_lap_cooldown():

	await get_tree().create_timer(
		0.8
	).timeout

	lap_cooldown = false


func _complete_hunted():

	if not hunted_active:
		return

	hunted_active = false

	player_car.controls_enabled = false

	for cop in police_cars:
		cop.controls_enabled = false

	MusicManager.stop_music()

	hunted_completed.emit()

	main_scene.show_hunted_complete()


func _fail_hunted():

	if not hunted_active:
		return

	hunted_active = false

	player_car.controls_enabled = false

	for cop in police_cars:
		cop.controls_enabled = false

	MusicManager.stop_music()

	hunted_failed.emit()

	main_scene.show_hunted_failed()


func get_all_race_cars() -> Array:

	var cars := []

	if player_car:
		cars.append(player_car)

	for cop in police_cars:
		cars.append(cop)

	return cars


func force_player_camera():

	for cop in police_cars:

		if cop.has_node("Camera3D"):
			cop.get_node("Camera3D").current = false

	if player_car and player_car.has_node("Camera3D"):
		player_car.get_node("Camera3D").current = true

func _apply_player_color(
	car: CarController
) -> void:

	var color: Color =Cars.selected_color

	if car.has_node(
		"ModelRoot/Body"
	):

		var body := car.get_node(
			"ModelRoot/Body"
		)

		for child in body.get_children():

			if child is MeshInstance3D:

				var mat :BaseMaterial3D=child.get_active_material(0)

				if mat is BaseMaterial3D:

					mat.albedo_color =color
