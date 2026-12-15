class_name PoliceController
extends CarController

@export var target_car: CarController
var police_weight: float = 2050
# 0 = Chaser
# 1 = Interceptor
# 2 = Roadblock

var wrecked: bool = false
@export var police_role := 0
@export var police_health: float = 100.0
@export var wreck_speed_threshold: float = 20.0


@export var spawn_yaw_degrees := 0.0
@export var match_player_direction_on_spawn := true
@export var face_target_on_spawn := false

# Aggressive tuning with anti-pinning guardrails
@export var min_player_clearance := 6.2
@export var final_wps_to_calm := 2
@export var final_wp_clearance := 10.5

var pursuit_distance := 40.0
var attack_distance := 15.0

var _flank_side := 0.0
var _flank_timer := 0.0
var _smooth_steer := 0.0
var _ram_cooldown := 0.0


func _ready() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return

	if match_player_direction_on_spawn and is_instance_valid(target_car):
		var p_fwd := -target_car.transform.basis.z
		p_fwd.y = 0.0
		if p_fwd.length_squared() > 0.0001:
			p_fwd = p_fwd.normalized()
			var look_target := global_position + p_fwd
			if global_position.distance_squared_to(look_target) > 0.0001:
				look_at(look_target, Vector3.UP)
	elif face_target_on_spawn and is_instance_valid(target_car):
		var look_pos := Vector3(
			target_car.global_position.x,
			global_position.y,
			target_car.global_position.z
		)
		if global_position.distance_to(look_pos) > 0.01:
			look_at(look_pos, Vector3.UP)

	if not is_zero_approx(spawn_yaw_degrees):
		rotate_y(deg_to_rad(spawn_yaw_degrees))

	_flank_side = -1.0 if (get_instance_id() % 2 == 0) else 1.0
	_flank_timer = randf_range(2.5, 4.5)


func _is_near_final_waypoints() -> bool:
	if final_wps_to_calm <= 0 or not is_instance_valid(target_car):
		return false
	var wp_count := target_car.waypoints.size()
	if wp_count <= final_wps_to_calm:
		return false
	return target_car.current_wp >= wp_count - final_wps_to_calm


func _update_ai_inputs(delta: float) -> void:
	if not is_instance_valid(target_car):
		ai_throttle = 0.0
		ai_brake = 1.0
		ai_steer = 0.0
		return

	if _ram_cooldown > 0.0:
		_ram_cooldown = maxf(_ram_cooldown - delta, 0.0)

	var to_player := target_car.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	if distance < 0.1:
		ai_throttle = 0.0
		ai_brake = 1.0
		ai_steer = 0.0
		return

	var near_end := _is_near_final_waypoints()
	var active_clearance := final_wp_clearance if near_end else min_player_clearance

	# High-aggression rubberband when behind, pacing when right beside you
	var rubberband := 1.0
	if distance > 350.0:
		rubberband = 1.65
	elif distance > 200.0:
		rubberband = 1.45
	elif distance > 100.0:
		rubberband = 1.28
	elif distance > 45.0:
		rubberband = 1.15
	elif distance < active_clearance:
		rubberband = 0.85

	if police_role == 1:
		rubberband += 0.14
	elif police_role == 2:
		rubberband = minf(rubberband, 1.18)

	var player_forward := -target_car.transform.basis.z
	player_forward.y = 0.0
	player_forward = player_forward.normalized() if player_forward.length_squared() > 0.0001 else Vector3.FORWARD

	var player_right := Vector3.UP.cross(player_forward).normalized()

	var my_forward := -transform.basis.z
	my_forward.y = 0.0
	my_forward = my_forward.normalized() if my_forward.length_squared() > 0.0001 else Vector3.FORWARD

	if _flank_timer > 0.0:
		_flank_timer -= delta
	else:
		_flank_side *= -1.0
		_flank_timer = randf_range(2.5, 4.5)

	var player_vel_flat := target_car.velocity
	player_vel_flat.y = 0.0
	var player_speed := player_vel_flat.length()
	var lead_dist := clampf(player_speed * 1.1, 15.0, 65.0)

	var target_position := target_car.global_position

	match police_role:
		# Chaser: aggressive side-swipe & rear-quarter PIT pressure, leaving front escape lane open
		0:
			var side_gap := 3.8 if near_end else 2.7
			var rear_offset := -3.5 if near_end else -1.2
			target_position = (
				target_car.global_position
				+ player_forward * rear_offset
				+ player_right * (_flank_side * side_gap)
			)

		# Interceptor: cuts diagonally across the front-quarter without dead-stopping on the bumper
		1:
			var intercept_lead := lead_dist if distance > 18.0 else (11.0 if near_end else 6.5)
			var side_gap := 3.6 if near_end else 2.4
			target_position = (
				target_car.global_position
				+ player_forward * intercept_lead
				+ player_right * (_flank_side * side_gap)
			)

		# Roadblock: stages ahead on one side so there is always a tight gap to thread
		2:
			if distance > 32.0:
				target_position = (
					target_car.global_position
					+ player_forward * minf(lead_dist + 22.0, 85.0)
					+ player_right * (_flank_side * 2.2)
				)
			else:
				target_position = (
					target_car.global_position
					+ player_forward * 4.0
					+ player_right * (_flank_side * 3.8)
				)

	var ramming := (
		distance < attack_distance
		and distance > active_clearance
		and _ram_cooldown <= 0.0
		and police_role != 2
	)
	if ramming:
		# Aim for a hard side-slam / PIT angle rather than pinning the front grille
		target_position = (
			target_car.global_position
			- player_forward * 0.8
			+ player_right * (_flank_side * 1.35)
		)

	# Trigger brief rebound cooldown if already body-to-body so cops don't glue to you
	if distance <= active_clearance:
		_ram_cooldown = 0.65

	var desired_direction := target_position - global_position
	desired_direction.y = 0.0
	desired_direction = desired_direction.normalized() if desired_direction.length_squared() > 0.01 else my_forward

	var angle := my_forward.signed_angle_to(desired_direction, Vector3.UP)
	var steer_strength := 4.4 if ramming else 3.5
	var raw_steer := clampf(angle * steer_strength, -1.0, 1.0)
	var steer_lerp_speed := 10.5 if ramming else 7.0
	_smooth_steer = lerpf(_smooth_steer, raw_steer, clampf(delta * steer_lerp_speed, 0.0, 1.0))

	ai_steer = clampf(_smooth_steer, -1.0, 1.0)

	var base_throttle := (1.32 if ramming else 1.12) * rubberband

	# Prevent nose-pinning: if too close or player is nearly stopped, match pace instead of bulldozing
	if distance < active_clearance:
		var player_slow := player_speed < 8.0
		base_throttle = 0.35 if player_slow else minf(base_throttle, 0.78)
		if near_end:
			base_throttle = minf(base_throttle, 0.55)

	ai_throttle = clampf(base_throttle, 0.0, 1.4)
	ai_brake = 0.12 if (distance < active_clearance * 0.85 and player_speed < 10.0) else 0.0

	if absf(angle) > 2.6 and not ramming:
		ai_brake = maxf(ai_brake, 0.1)

	# Unstuck logic: back/peel outward laterally first so they don't wedge into the player
	if avg_speed < 5.0:
		stuck_time += delta
	else:
		stuck_time = 0.0

	if stuck_time > 1.3 and not unstucking:
		unstucking = true
		unstuck_time = 0.95
		stuck_time = 0.0

	if unstucking:
		unstuck_time -= delta
		ai_throttle = 0.95
		ai_brake = 0.0
		# Peel toward assigned flank side first, then re-aim at target
		var peel_dir := (desired_direction + player_right * (_flank_side * 1.4)).normalized()
		var escape_angle := my_forward.signed_angle_to(peel_dir, Vector3.UP)
		ai_steer = clampf(escape_angle * 4.5, -1.0, 1.0)

		if unstuck_time <= 0.0:
			unstucking = false
func take_player_hit(player_car: CarController) -> void:
	if wrecked:
		return

	var player_weight: float = player_car.weight_kg
	var police_weight: float = 2050

	var relative_speed: float = (
		player_car.velocity - velocity
	).length()

	if relative_speed < wreck_speed_threshold:
		return

	var weight_factor: float = player_weight / maxf(police_weight, 1.0)

	var damage: float = (
	(relative_speed - wreck_speed_threshold)
	* weight_factor
	* 5.0
)

	if police_role == 2:
		damage *= 1.5

	police_health -= damage

	if police_health <= 0.0:
		wreck_police_car(player_car)
func wreck_police_car(player_car: CarController) -> void:
	if wrecked:
		return

	wrecked = true

	var hit_dir: Vector3 = (
		global_position - player_car.global_position
	).normalized()

	velocity += hit_dir * 40.0
	velocity.y += 12.0

	ai_throttle = 0.0
	ai_brake = 1.0
	ai_steer = 0.0

	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)

	var tween: Tween = create_tween()

	tween.parallel().tween_property(
		self,
		"rotation:y",
		rotation.y + randf_range(8.0, 16.0),
		1.5
	)

	tween.parallel().tween_property(
		self,
		"global_position:y",
		global_position.y + 2.0,
		0.4
	)

	tween.tween_interval(2.5)

	tween.finished.connect(func():
		queue_free()
	)
