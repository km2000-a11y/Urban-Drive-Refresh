extends Node

var player_car_path: String = ""

var player_car: CarController = null
var cop_cars: Array[CarController] = []

var chase_active := false
var waypoint_list := []

var cops_spawned := 0

const INITIAL_COPS := 6
const SQUAD_SIZE := 3

var next_spawn_waypoint := 5
var total_time := 150.0
var time_left := 150.0

var hud: Node = null
var main_scene: Node = null

const COP_COUNT := 20
const COP_SCENE := preload("res://Scenes/police_caprice.tscn")

signal chase_failed()
signal chase_completed()
signal time_left_updated(time_left)

func spawn_chase(scene: Node) -> void:
	chase_active = false

	if player_car and player_car.is_inside_tree():
		player_car.queue_free()

	for cop in cop_cars:
		if cop and cop.is_inside_tree():
			cop.queue_free()

	cop_cars.clear()

	cops_spawned = 0
	next_spawn_waypoint = 5

	await get_tree().process_frame

	main_scene = scene

	var root := scene.get_node(
		TrackName.track_name
	)

	var wp_root := scene.find_child(
		"Waypoints",
		true,
		false
	)

	waypoint_list.clear()

	if wp_root:
		waypoint_list = wp_root.get_children()

	# PLAYER

	var player_scene := load(
		player_car_path
	)

	player_car = player_scene.instantiate() as CarController

	player_car.is_ai = false
	player_car.controls_enabled = false
	player_car.driver_name = "Fugitive"
	player_car.car_name = Cars.selected_car_name

	player_car.global_transform = root.get_node(
		"SpawnPoint"
	).global_transform

	scene.add_child(player_car)

	player_car.apply_stats()

	_apply_player_color(
		player_car
	)

	# INITIAL POLICE WAVE

	for i in range(INITIAL_COPS):

		if waypoint_list.size() < 2:
			break

		var cop := COP_SCENE.instantiate() as CarController

		scene.add_child(cop)

		cop.add_to_group("cars")

		cop.target_car = player_car

		cop.is_ai = true
		cop.controls_enabled = false

		cop.driver_name = "Police"
		cop.car_name = "Brutus Sheriff"

		if i < 3:
			cop.police_role = 0
		elif i < 5:
			cop.police_role = 1
		else:
			cop.police_role = 2

		var wp_a := waypoint_list[
			i % waypoint_list.size()
		] as Node3D

		var wp_b := waypoint_list[
			(i + 1) % waypoint_list.size()
		] as Node3D

		var t := randf()

		var spawn_pos := wp_a.global_position.lerp(
			wp_b.global_position,
			t
		)

		var dir := (
			wp_b.global_position -
			wp_a.global_position
		).normalized()

		var right := dir.cross(
			Vector3.UP
		).normalized()

		spawn_pos += right * randf_range(
			-2.0,
			2.0
		)

		cop.global_position = spawn_pos

		cop.look_at(
			spawn_pos + dir,
			Vector3.UP
		)

		cop.top_speed_kmh *= 1.25
		cop.zero_to_hundred *= 0.60

		cop.apply_stats()

		cop_cars.append(cop)

		cops_spawned += 1

	await get_tree().process_frame
	await get_tree().process_frame

	for cam in scene.find_children(
		"*",
		"Camera3D",
		true,
		false
	):
		cam.current = false

	if player_car.has_node("Camera3D"):
		player_car.get_node(
			"Camera3D"
		).current = true

	if wp_root:

		player_car.set_waypoints(
			wp_root
		)

		for cop in cop_cars:
			cop.set_waypoints(
				wp_root
			)

	time_left = total_time

	hud = scene.get_node_or_null(
		"CopChaseHud"
	)

	if hud:
		hud.update_time_left(
			time_left
		)

	RaceResults.clear()

	scene.get_node(
		"Start"
	).start_countdown(
		get_all_race_cars()
	)
func on_countdown_finished():

	chase_active = true

	if player_car:
		player_car.controls_enabled = true

	for cop in cop_cars:

		if is_instance_valid(cop):
			cop.controls_enabled = true

	MusicManager.play_race_music()
func update_chase(delta: float) -> void:

	if not chase_active:
		return

	if not is_instance_valid(player_car):
		return

	time_left -= delta

	if hud:
		hud.update_time_left(
			time_left
		)

	emit_signal(
		"time_left_updated",
		time_left
	)

	# Spawn reinforcement squads as the player progresses

	if waypoint_list.size() > 1:

		var player_wp :int= player_car.current_wp

		if (
			player_wp >= next_spawn_waypoint
			and cops_spawned < COP_COUNT
		):

			for i in range(SQUAD_SIZE):

				if cops_spawned >= COP_COUNT:
					break

				var cop := COP_SCENE.instantiate() as CarController

				main_scene.add_child(cop)
				if cop.has_node("Camera3D"):
						cop.get_node("Camera3D").current = false

						if player_car and player_car.has_node("Camera3D"):
							player_car.get_node("Camera3D").current = true
				cop.add_to_group("cars")

				cop.target_car = player_car

				cop.is_ai = true
				cop.controls_enabled = true

				cop.driver_name = "Police"
				cop.car_name = "Brutus Sheriff"

				var role_roll := randi() % 10

				if role_roll < 6:
					cop.police_role = 0
				elif role_roll < 8:
					cop.police_role = 1
				else:
					cop.police_role = 2

				var spawn_wp := (
					player_wp + 4
				) % waypoint_list.size()

				var wp_a := waypoint_list[
					spawn_wp
				] as Node3D

				var wp_b := waypoint_list[
					(spawn_wp + 1)
					% waypoint_list.size()
				] as Node3D

				var t := float(i + 1) / float(
					SQUAD_SIZE + 1
				)

				var spawn_pos := wp_a.global_position.lerp(
					wp_b.global_position,
					t
				)

				var dir := (
					wp_b.global_position -
					wp_a.global_position
				).normalized()

				var right := dir.cross(
					Vector3.UP
				).normalized()

				spawn_pos += right * randf_range(
					-2.0,
					2.0
				)

				cop.global_position = spawn_pos

				cop.look_at(
					spawn_pos + dir,
					Vector3.UP
				)

				cop.top_speed_kmh *= 1.25
				cop.zero_to_hundred *= 0.60

				cop.apply_stats()

				cop.set_waypoints(
	main_scene.find_child(
		"Waypoints",
		true,
		false
	)
)

				cop_cars.append(cop)

				cops_spawned += 1

			next_spawn_waypoint += 5

	# LOSE IF TIME RUNS OUT

	if time_left <= 0.0:

		chase_active = false

		player_car.controls_enabled = false
		player_car.race_finished = true

		emit_signal(
			"chase_completed"
		)
func player_completed_lap():

	if not chase_active:
		return

	chase_active = false

	if player_car:
		player_car.controls_enabled = false
		player_car.race_finished = true

	emit_signal(
		"chase_completed"
	)

func get_all_race_cars() -> Array:

	var arr := []

	if player_car:
		arr.append(
			player_car
		)

	for cop in cop_cars:
		arr.append(
			cop
		)

	return arr

func _apply_player_color(
	car: CarController
) -> void:

	if car.car_name == "Brutus Sheriff":
		return

	var color := Cars.selected_color

	if car.has_node(
		"ModelRoot/Body"
	):

		var body := car.get_node(
			"ModelRoot/Body"
		)

		for child in body.get_children():

			if child is MeshInstance3D:

				var mat :BaseMaterial3D= child.get_active_material(
					0
				)

				if mat is BaseMaterial3D:
					mat.albedo_color = color
