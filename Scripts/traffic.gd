extends CharacterBody3D

@export var base_speed := 18.0
@export var turn_speed := 3.0
@export var waypoint_reach_distance := 8.0
@export var front_ray_length := 25.0

const GRAVITY := 30.0

var current_speed := 18.0

var current_wp := 0
var waypoints : Array = []

var target_steer := 0.0
var current_steer := 0.0

func set_waypoints(root: Node) -> void:
	waypoints.clear()

	for child in root.get_children():
		if child is Node3D:
			waypoints.append(child)

func _physics_process(delta: float) -> void:

	if waypoints.is_empty():
		return

	var forward: Vector3 = -transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	current_wp = clampi(
		current_wp,
		0,
		waypoints.size() - 1
	)

	var wp: Node3D = waypoints[current_wp] as Node3D

	var to_wp: Vector3 = (
		wp.global_position
		- global_position
	)

	to_wp.y = 0.0

	var distance: float = to_wp.length()

	# Advance waypoint
	if distance < waypoint_reach_distance:

		current_wp = (
			current_wp + 1
		) % waypoints.size()

		wp = waypoints[current_wp] as Node3D

		to_wp = (
			wp.global_position
			- global_position
		)

		to_wp.y = 0.0

	# Skip waypoints behind us
	if to_wp.length() > 0.1:

		var desired_dir: Vector3 = (
			to_wp.normalized()
		)

		if forward.dot(desired_dir) < -0.25:

			current_wp = (
				current_wp + 1
			) % waypoints.size()

			wp = waypoints[current_wp] as Node3D

			to_wp = (
				wp.global_position
				- global_position
			)

			to_wp.y = 0.0

	var target_steer_local: float = 0.0

	if to_wp.length() > 0.1:

		var desired_dir: Vector3 = (
			to_wp.normalized()
		)

		var angle: float = (
			forward.signed_angle_to(
				desired_dir,
				Vector3.UP
			)
		)

		target_steer_local = clamp(
			angle * 1.5,
			-0.5,
			0.5
		)

	var desired_speed: float = base_speed

	# Traffic ahead
	for body: Node in get_tree().get_nodes_in_group("traffic"):

		if body == self:
			continue

		if not body is CharacterBody3D:
			continue

		var other: CharacterBody3D = body

		var offset: Vector3 = (
			other.global_position
			- global_position
		)

		offset.y = 0.0

		var dist: float = offset.length()

		if dist > 10.0:
			continue

		var dir: Vector3 = offset.normalized()

		if forward.dot(dir) < 0.75:
			continue

		desired_speed = min(
			desired_speed,
			base_speed * 0.5
		)

	# Racer ahead
	for body: Node in get_tree().get_nodes_in_group("cars"):

		if not body is CarController:
			continue

		var car: CarController = body

		var offset: Vector3 = (
			car.global_position
			- global_position
		)

		offset.y = 0.0

		var dist: float = offset.length()

		if dist > 10.0:
			continue

		var dir: Vector3 = offset.normalized()

		if forward.dot(dir) < 0.75:
			continue

		desired_speed = min(
			desired_speed,
			base_speed * 0.5
		)

	current_speed = move_toward(
		current_speed,
		desired_speed,
		delta * 3.0
	)

	current_steer = move_toward(
		current_steer,
		target_steer_local,
		turn_speed * delta
	)

	rotation.y += (
		current_steer
		* turn_speed
		* delta
	)

	var target_velocity: Vector3 = (
		-transform.basis.z
		* current_speed
	)

	velocity.x = lerpf(
		velocity.x,
		target_velocity.x,
		delta * 4.0
	)

	velocity.z = lerpf(
		velocity.z,
		target_velocity.z,
		delta * 4.0
	)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.01

	move_and_slide()
