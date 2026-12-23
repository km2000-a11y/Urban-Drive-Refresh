class_name PoliceController
extends CarController


# =========================================================
# POLICE AI
#
# ROLES:
# 0 = CHASER
# 1 = INTERCEPTOR
# 2 = BLOCKER
#
# Designed for fun arcade police pursuits.
# They shove hard enough to turn you, brake in front of you,
# and box you in as soon as you slow down.
# =========================================================


@export var target_car: CarController
@export var police_role: int = 0
@export_range(0.0, 1.0) var aggression: float = 0.5
@export var parked: bool = false

@export var police_health: float = 100.0
@export var wreck_speed_threshold: float = 11.0

var wrecked: bool = false

@export var spawn_yaw_degrees: float = 0.0
@export var match_player_direction_on_spawn: bool = true
@export var face_target_on_spawn: bool = false


# =========================================================
# TUNING
# =========================================================

const ROAD_FOLLOW_DISTANCE: float = 40.0
const ENGAGE_DISTANCE: float = 13.0

# rad/s. A spin dies out at 6 rad/s², so it turns the car by about spin² / 12 rad:
# 1.0 = 5 degrees, 2.0 = 19 degrees.
const PIT_SPIN: float = 2.4
const SIDE_SLAM_SPIN: float = 1.1

const BRAKE_CHECK_SPEED_KEPT: float = 0.85

# Longer cooldown means fewer repeated attacks.
const CONTACT_COOLDOWN: float = 1.6
const REGROUP_TIME: float = 0.9

# Boxing in: below this player speed (m/s) nobody backs off any more.
const BOX_IN_SPEED: float = 10.0
const BOX_IN_RANGE: float = 18.0
const PIN_RANGE: float = 6.5

# Heavy vehicles resist police attacks.
const WEIGHT_RESIST_SCALE: float = 0.65
const MIN_HIT_EFFECT: float = 0.20

const PARKED_WAKE_DISTANCE: float = 22.0

# Driving behavior.
const STEERING_STRENGTH: float = 2.2
const STEERING_RESPONSE: float = 5.0

const CORNER_SLOWDOWN_ANGLE: float = 0.65
const SHARP_CORNER_ANGLE: float = 1.2

# Road driving: outside this range, or without a clear line to the target,
# the cop drives the road with the racing AI (corner braking, walls, traffic).
const DIRECT_RANGE: float = 45.0
const SIGHT_INTERVAL: float = 0.1
const SIGHT_HEIGHT: float = 0.8

const STUCK_SPEED: float = 2.0
const STUCK_DELAY: float = 2.0
const REVERSE_DURATION: float = 1.0


# =========================================================
# INTERNAL VARIABLES
# =========================================================

var _flank_side: float = 1.0
var _flank_timer: float = 0.0

var _smooth_steer: float = 0.0

var _contact_cooldown: float = 0.0
var _regroup_time: float = 0.0
var _damage_cooldown: float = 0.0

var _nav: CarAI = null
var _sight_timer: float = 0.0
var _has_sight: bool = false


# =========================================================
# READY
# =========================================================

func _ready() -> void:

	if get_instance_id() % 2 == 0:
		_flank_side = -1.0
	else:
		_flank_side = 1.0

	_flank_timer = randf_range(5.0, 8.0)

	await get_tree().process_frame

	if not is_inside_tree():
		return

	if match_player_direction_on_spawn and is_instance_valid(target_car):

		var player_forward: Vector3 = _flat(
			-target_car.global_transform.basis.z
		)

		if player_forward.length_squared() > 0.0001:
			look_at(
				global_position + player_forward,
				Vector3.UP
			)

	elif face_target_on_spawn and is_instance_valid(target_car):

		var look_position: Vector3 = target_car.global_position
		look_position.y = global_position.y

		if global_position.distance_to(look_position) > 0.01:
			look_at(look_position, Vector3.UP)

	if not is_zero_approx(spawn_yaw_degrees):
		rotate_y(deg_to_rad(spawn_yaw_degrees))


# =========================================================
# SET FLANK
# =========================================================

func set_flank(side: float) -> void:

	if side < 0.0:
		_flank_side = -1.0
	else:
		_flank_side = 1.0


# =========================================================
# MAIN AI
# =========================================================

func _update_ai_inputs(delta: float) -> void:

	if wrecked or not is_instance_valid(target_car):
		_set_inputs(0.0, 1.0, 0.0)
		return

	_update_timers(delta)

	var to_player: Vector3 = target_car.global_position - global_position
	to_player.y = 0.0

	var distance: float = to_player.length()

	# -----------------------------------------------------
	# PARKED ROADBLOCK
	# -----------------------------------------------------

	if parked:

		var player_forward: Vector3 = _flat(
			-target_car.global_transform.basis.z
		)

		var player_passed: bool = (
			to_player.dot(player_forward) > 0.0
			and distance < 40.0
		)

		if distance < PARKED_WAKE_DISTANCE or player_passed:

			parked = false
			police_role = 0

		else:

			_set_inputs(0.0, 1.0, 0.0)
			return

	# -----------------------------------------------------
	# FLANK TIMER
	# -----------------------------------------------------

	_flank_timer -= delta

	if _flank_timer <= 0.0:

		_flank_side *= -1.0
		_flank_timer = randf_range(5.0, 8.0)

	# -----------------------------------------------------
	# DIRECTIONS
	# -----------------------------------------------------

	var my_forward: Vector3 = _flat(
		-global_transform.basis.z
	)

	var player_forward: Vector3 = _flat(
		-target_car.global_transform.basis.z
	)

	var player_right: Vector3 = Vector3.UP.cross(
		player_forward
	).normalized()

	var player_velocity: Vector3 = target_car.velocity
	player_velocity.y = 0.0

	var player_speed: float = player_velocity.length()

	var my_velocity: Vector3 = velocity
	my_velocity.y = 0.0

	var my_speed: float = my_velocity.length()

	# -----------------------------------------------------
	# PLAYER PREDICTION
	# -----------------------------------------------------

	# Meaner cops look further ahead and cut corners on you.

	var lead_time: float = clampf(
		distance / 60.0,
		0.0,
		0.45 + aggression * 0.35
	)

	var predicted_position: Vector3 = (
		target_car.global_position
		+ player_velocity * lead_time
	)

	# Position relative to player.

	var along: float = -to_player.dot(player_forward)
	var lateral: float = -to_player.dot(player_right)

	# -----------------------------------------------------
	# DEFAULT DRIVING
	# -----------------------------------------------------

	var target_position: Vector3 = predicted_position

	var throttle: float = 1.0
	var brake: float = 0.0

	# -----------------------------------------------------
	# RECOVER AFTER CONTACT
	# -----------------------------------------------------

	var boxing_in: bool = (
		player_speed < BOX_IN_SPEED
		and distance < BOX_IN_RANGE
	)

	if boxing_in:

		# Chasers lean on the car, the others park across its nose.
		target_position = target_car.global_position

		if police_role != 0:
			target_position += player_forward * 4.0

		if distance > PIN_RANGE and my_speed > player_speed + 9.0:
			throttle = 0.0
			brake = 0.5

	elif _regroup_time > 0.0:

		target_position = (
			target_car.global_position
			- player_forward * 10.0
			+ player_right * (_flank_side * 3.0)
		)

		throttle = 0.65

	# -----------------------------------------------------
	# FOLLOW ROAD WHEN FAR BEHIND
	# -----------------------------------------------------

	elif distance > ROAD_FOLLOW_DISTANCE and along < 0.0:

		target_position = _road_point_ahead()

		throttle = 1.0 + _catch_up_boost(distance)

	# -----------------------------------------------------
	# POLICE ROLES
	# -----------------------------------------------------

	else:

		match police_role:

			0:
				# =========================================
				# CHASER
				# =========================================

				# Follow player closely.
				# Gentle attempts to pressure rear quarter.

				if distance < ENGAGE_DISTANCE:

					target_position = (
						predicted_position
						- player_forward * 2.5
						+ player_right * (_flank_side * 0.7)
					)

					throttle = 1.0 + aggression * 0.10

				else:

					target_position = (
						predicted_position
						- player_forward * 4.0
					)

					throttle = 1.0 + _catch_up_boost(distance)


			1:
				# =========================================
				# INTERCEPTOR
				# =========================================

				# Attempt to get ahead of player.
				# Avoid harsh brake checks.

				if along > 3.0 and along < 25.0:

					target_position = _block_point(player_forward, player_right, lateral)
					var pace: Vector2 = _hold_speed(my_speed, player_speed * 0.85)
					throttle = pace.x
					brake = pace.y

				else:

					target_position = (
						predicted_position
						+ player_forward * 15.0
						+ player_right * (_flank_side * 2.0)
					)

					throttle = 1.0 + _catch_up_boost(distance)


			2:
				# =========================================
				# BLOCKER
				# =========================================

				# Get ahead and interfere with player's route.
				# No sudden aggressive sideways attacks.

				if along > 5.0 and distance < 35.0:

					target_position = _block_point(player_forward, player_right, lateral)
					var pace: Vector2 = _hold_speed(my_speed, player_speed * 0.65)
					throttle = pace.x
					brake = pace.y

				else:

					target_position = (
						predicted_position
						+ player_forward * 25.0
					)

					throttle = 1.0 + _catch_up_boost(distance)


	# =====================================================
	# ROAD DRIVING
	# =====================================================

	# Far away, or the target is round a corner / behind a wall: drive the road
	# like a racer instead of aiming through the scenery.
	_sight_timer -= delta
	if _sight_timer <= 0.0:
		_sight_timer = SIGHT_INTERVAL
		_has_sight = _clear_line(target_position) and _clear_line(target_car.global_position)

	if (distance > DIRECT_RANGE or not _has_sight) and not unstucking:
		_drive_road(delta, distance)
		return

	# =====================================================
	# STEERING
	# =====================================================

	var desired_direction: Vector3 = _flat(
		target_position - global_position
	)

	if desired_direction == Vector3.ZERO:
		desired_direction = my_forward

	var angle: float = my_forward.signed_angle_to(
		desired_direction,
		Vector3.UP
	)

	var raw_steer: float = clampf(
		angle * STEERING_STRENGTH,
		-1.0,
		1.0
	)

	_smooth_steer = lerpf(
		_smooth_steer,
		raw_steer,
		clampf(delta * STEERING_RESPONSE, 0.0, 1.0)
	)

	var steer: float = _smooth_steer

	# =====================================================
	# CORNER SPEED CONTROL
	# =====================================================

	var turn_angle: float = absf(angle)

	if turn_angle > SHARP_CORNER_ANGLE:

		if my_speed > 15.0:

			throttle = minf(throttle, 0.35)
			brake = maxf(brake, 0.25)

	elif turn_angle > CORNER_SLOWDOWN_ANGLE:

		if my_speed > 22.0:

			throttle = minf(throttle, 0.65)
			brake = maxf(brake, 0.10)

	# =====================================================
	# STUCK DETECTION
	# =====================================================

	if not unstucking:

		# Holding the player against something isn't being stuck.
		var pinning: bool = boxing_in and distance < PIN_RANGE

		if my_speed < STUCK_SPEED and throttle > 0.3 and not pinning:

			stuck_time += delta

		else:

			stuck_time = 0.0

		if stuck_time > STUCK_DELAY:

			unstucking = true
			unstuck_time = REVERSE_DURATION
			stuck_time = 0.0

	# =====================================================
	# UNSTUCK
	# =====================================================

	if unstucking:

		unstuck_time -= delta

		if unstuck_time > 0.0:

			reversing = true
			current_gear = -1

			throttle = 0.7
			brake = 0.0

			if angle < 0.0:
				steer = 0.6
			else:
				steer = -0.6

		else:

			unstucking = false
			reversing = false
			current_gear = 1

			throttle = 0.7
			brake = 0.0

	# =====================================================
	# FINAL INPUTS
	# =====================================================

	throttle = clampf(throttle, 0.0, 1.2)

	_set_inputs(throttle, brake, steer)


# =========================================================
# TIMERS
# =========================================================

func _update_timers(delta: float) -> void:

	_contact_cooldown = maxf(
		_contact_cooldown - delta,
		0.0
	)

	_regroup_time = maxf(
		_regroup_time - delta,
		0.0
	)

	_damage_cooldown = maxf(
		_damage_cooldown - delta,
		0.0
	)


# =========================================================
# INPUTS
# =========================================================

func _set_inputs(
	throttle: float,
	brake: float,
	steer: float
) -> void:

	ai_throttle = throttle
	ai_brake = brake
	ai_steer = clampf(steer, -1.0, 1.0)


# =========================================================
# BLOCKING FROM IN FRONT
# =========================================================

## A point further up the road, on the player's line. It must stay ahead of
## the cop: aiming back at the player made cops in front turn round.
func _block_point(
	player_forward: Vector3,
	player_right: Vector3,
	lateral: float
) -> Vector3:

	return (
		global_position
		+ player_forward * 14.0
		- player_right * clampf(lateral, -5.0, 5.0)
	)


## (throttle, brake) that settles at `wanted` m/s.
func _hold_speed(my_speed: float, wanted: float) -> Vector2:

	if my_speed > wanted + 2.0:
		return Vector2(0.0, 0.5 + aggression * 0.4)

	return Vector2(1.0 if my_speed < wanted else 0.3, 0.0)


# =========================================================
# CATCH UP BOOST
# =========================================================

func _catch_up_boost(distance: float) -> float:

	# Mild catch-up assistance.
	# No ridiculous acceleration.

	var boost: float = clampf(
		(distance - 50.0) / 300.0,
		0.0,
		0.15
	)

	return boost * (0.5 + aggression * 0.5)


# =========================================================
# ROAD DRIVING (racing AI)
# =========================================================

func _drive_road(delta: float, distance: float) -> void:
	if _nav == null:
		_nav = CarAI.new(self)
		_nav.set_driver(1.05, clampf(0.6 + aggression * 0.4, 0.0, 1.0))
	stuck_time = 0.0
	_nav.update(delta)
	# Same mild catch-up help as before when far behind.
	ai_throttle = clampf(ai_throttle * (1.0 + _catch_up_boost(distance)), 0.0, 1.2)
	_smooth_steer = ai_steer


## True when nothing solid (walls, buildings) is between the cop and `point`.
## Other cars don't count: they move, and ramming through them is the point.
func _clear_line(point: Vector3) -> bool:
	var world := get_world_3d()
	if world == null:
		return true
	var from := global_position + Vector3.UP * SIGHT_HEIGHT
	var to := point + Vector3.UP * SIGHT_HEIGHT
	var exclude: Array[RID] = [get_rid()]
	if is_instance_valid(target_car):
		exclude.append(target_car.get_rid())
	for _i in 4:
		var hit := world.direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(from, to, 0xFFFFFFFF, exclude))
		if hit.is_empty():
			return true
		var col = hit.get("collider")
		if col is CharacterBody3D or col is RigidBody3D:
			exclude.append(hit["rid"])   # a car: look past it
			continue
		return false
	return true


# =========================================================
# ROAD FOLLOWING
# =========================================================

func _road_point_ahead() -> Vector3:

	var count: int = waypoints.size()

	if count < 2 or progress_idx < 0:
		return target_car.global_position

	var next_index: int = (progress_idx + 2) % count

	var waypoint: Node3D = waypoints[next_index] as Node3D

	if is_instance_valid(waypoint):
		return waypoint.global_position

	return target_car.global_position


# =========================================================
# VECTOR HELPER
# =========================================================

func _flat(v: Vector3) -> Vector3:

	v.y = 0.0

	if v.length_squared() > 0.0001:
		return v.normalized()

	return Vector3.ZERO


# =========================================================
# CAR CONTACT
# =========================================================

func _on_car_contact(other_car: CarController) -> void:

	if wrecked:
		return

	if other_car != target_car:
		return

	# Player may damage the police vehicle.
	take_player_hit(other_car)

	if wrecked:
		return

	if _contact_cooldown > 0.0:
		return

	_contact_cooldown = CONTACT_COOLDOWN

	# =====================================================
	# CONTACT POSITION
	# =====================================================

	var player_forward: Vector3 = _flat(
		-other_car.global_transform.basis.z
	)

	var player_right: Vector3 = Vector3.UP.cross(
		player_forward
	).normalized()

	var offset: Vector3 = global_position - other_car.global_position

	var along: float = offset.dot(player_forward)
	var side: float = offset.dot(player_right)

	# =====================================================
	# CONTACT STRENGTH
	# =====================================================

	var relative_velocity: Vector3 = velocity - other_car.velocity
	relative_velocity.y = 0.0

	var relative_speed: float = relative_velocity.length()

	var strength: float = clampf(
		relative_speed / 18.0,
		0.45,
		1.0
	) * lerpf(0.7, 1.1, aggression)

	# =====================================================
	# WEIGHT RESISTANCE
	# =====================================================

	var effect: float = clampf(
		mass / maxf(other_car.mass, 1.0) * WEIGHT_RESIST_SCALE,
		MIN_HIT_EFFECT,
		1.0
	)

	# =====================================================
	# REAR QUARTER CONTACT
	# =====================================================

	if along < -0.5 and absf(side) > 0.4:

		other_car.apply_impact(
			signf(side) * PIT_SPIN * strength * effect,
			_kept(0.97, effect)
		)

		_regroup_time = REGROUP_TIME

	# =====================================================
	# SIDE CONTACT
	# =====================================================

	elif absf(side) > absf(along):

		other_car.apply_impact(
			signf(side) * SIDE_SLAM_SPIN * strength * effect,
			_kept(0.98, effect)
		)

		_regroup_time = REGROUP_TIME

	# =====================================================
	# FRONT BLOCK
	# =====================================================

	elif along > 0.0:

		other_car.apply_impact(
			0.0,
			_kept(BRAKE_CHECK_SPEED_KEPT, effect)
		)

		_regroup_time = REGROUP_TIME


# =========================================================
# SPEED RETENTION
# =========================================================

func _kept(base: float, effect: float) -> float:

	return 1.0 - (1.0 - base) * effect


# =========================================================
# PLAYER DAMAGES POLICE
# =========================================================

func take_player_hit(player_car: CarController) -> void:

	if wrecked:
		return

	if _damage_cooldown > 0.0:
		return

	var relative_velocity: Vector3 = player_car.velocity - velocity
	relative_velocity.y = 0.0

	var relative_speed: float = relative_velocity.length()

	if relative_speed < wreck_speed_threshold:
		return

	_damage_cooldown = 0.4

	# =====================================================
	# WEIGHT-BASED DAMAGE
	# =====================================================

	var player_mass: float = maxf(player_car.mass, 1.0)
	var police_mass: float = maxf(mass, 1.0)

	var weight_factor: float = pow(
		player_mass / police_mass,
		1.3
	)

	var damage: float = (
		relative_speed - wreck_speed_threshold
	) * weight_factor * 7.0

	# Blockers are more vulnerable when struck.
	if police_role == 2:
		damage *= 1.5

	police_health -= damage

	if police_health <= 0.0:
		wreck_police_car(player_car)


# =========================================================
# WRECK POLICE CAR
# =========================================================

func wreck_police_car(player_car: CarController) -> void:

	if wrecked:
		return

	wrecked = true

	# =====================================================
	# WRECK IMPULSE
	# =====================================================

	var hit_direction: Vector3 = (
		global_position - player_car.global_position
	).normalized()

	velocity += hit_direction * 25.0
	velocity.y += 7.0

	_set_inputs(0.0, 1.0, 0.0)

	# =====================================================
	# DISABLE COLLISION
	# =====================================================

	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)

	# =====================================================
	# WRECK ANIMATION
	# =====================================================

	var tween: Tween = create_tween()

	tween.parallel().tween_property(
		self,
		"rotation:y",
		rotation.y + randf_range(5.0, 9.0),
		1.5
	)

	tween.parallel().tween_property(
		self,
		"global_position:y",
		global_position.y + 1.5,
		0.4
	)

	tween.tween_interval(2.5)

	tween.finished.connect(queue_free)
