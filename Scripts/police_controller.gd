class_name PoliceController
extends CarController

@export var target_car: CarController

# 0 = Chaser
# 1 = Interceptor
# 2 = Roadblock
@export var police_role := 0

# Horizontal facing offset in degrees applied when matching player spawn direction
@export var spawn_yaw_degrees := 0.0
# If true, align yaw with target_car's forward direction on spawn
@export var match_player_direction_on_spawn := true
# Optional: turn toward target_car right when spawning (if valid)
@export var face_target_on_spawn := false

var pursuit_distance := 35.0
var attack_distance := 12.0

var _flank_side := 0.0
var _flank_timer := 0.0
var _smooth_steer := 0.0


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

	# Alternate left/right flanking bias using instance ID so cops spread out naturally
	_flank_side = -1.0 if (get_instance_id() % 2 == 0) else 1.0


func _update_ai_inputs(delta: float) -> void:
	if not is_instance_valid(target_car):
		ai_throttle = 0.0
		ai_brake = 1.0
		ai_steer = 0.0
		return

	var to_player := target_car.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	var rubberband := 1.0

	if distance > 400.0:
		rubberband = 1.6
	elif distance > 250.0:
		rubberband = 1.4
	elif distance > 150.0:
		rubberband = 1.25
	elif distance > 75.0:
		rubberband = 1.1
	elif distance < 15.0:
		rubberband = 0.9

	# Interceptors cheat a little more
	if police_role == 1:
		rubberband += 0.15

	# Roadblocks don't need much boost
	if police_role == 2:
		rubberband = minf(rubberband, 1.15)
	if distance < 0.1:
		ai_throttle = 0.0
		ai_brake = 1.0
		ai_steer = 0.0
		return

	var player_forward := -target_car.transform.basis.z
	player_forward.y = 0.0
	if player_forward.length_squared() < 0.0001:
		player_forward = Vector3.FORWARD
	else:
		player_forward = player_forward.normalized()

	var player_right := Vector3.UP.cross(player_forward).normalized()

	var my_forward := -transform.basis.z
	my_forward.y = 0.0
	if my_forward.length_squared() < 0.0001:
		my_forward = Vector3.FORWARD
	else:
		my_forward = my_forward.normalized()

	# Hold flanking side for several seconds so cops pressure both sides calmly/relentlessly
	if _flank_timer > 0.0:
		_flank_timer -= delta
	else:
		_flank_side *= -1.0
		_flank_timer = randf_range(3.0, 5.5)

	var player_vel_flat := target_car.velocity
	player_vel_flat.y = 0.0
	var lead_dist := clampf(player_vel_flat.length() * 1.1, 15.0, 65.0)

	var target_position := target_car.global_position

	match police_role:
		# Chaser: relentless pack pressure & quarter-panel boxing
		0:
			if distance > 14.0:
				target_position = target_car.global_position + player_right * (_flank_side * 3.8)
			else:
				target_position = target_car.global_position + player_right * (_flank_side * 1.6)

		# Interceptor: cuts ahead of the player's trajectory
		1:
			var intercept_lead := lead_dist if distance > 18.0 else 6.0
			target_position = (
				target_car.global_position
				+ player_forward * intercept_lead
				+ player_right * (_flank_side * 2.5)
			)

		# Roadblock: stages ahead and swings across to block escape
		2:
			if distance > 35.0:
				target_position = target_car.global_position + player_forward * minf(lead_dist + 20.0, 85.0)
			elif distance > 12.0:
				target_position = target_car.global_position + player_right * (_flank_side * 3.5)
			else:
				target_position = target_car.global_position

	# Close-range aggressive closing / t-bone pressure
	var ramming := distance < attack_distance
	if ramming:
		target_position = target_car.global_position + player_right * (_flank_side * 0.9)

	var desired_direction := target_position - global_position
	desired_direction.y = 0.0

	if desired_direction.length() < 0.1:
		desired_direction = my_forward
	else:
		desired_direction = desired_direction.normalized()

	var angle := my_forward.signed_angle_to(desired_direction, Vector3.UP)
	var steer_strength := 4.2 if ramming else 3.4
	var raw_steer := clampf(angle * steer_strength, -1.0, 1.0)
	var steer_lerp_speed := 10.0 if ramming else 6.5
	_smooth_steer = lerpf(_smooth_steer, raw_steer, delta * steer_lerp_speed)

	ai_steer = clampf(_smooth_steer, -1.0, 1.0)
	ai_throttle = 1.3 if ramming else 1.05
	ai_brake = 0.0

	# Minimal braking only on very sharp hairpins so pursuit stays relentless
	if absf(angle) > 2.7 and not ramming:
		ai_brake = 0.05

	# Unstuck logic: aggressive push forward/angled toward target
	if avg_speed < 5.0:
		stuck_time += delta
	else:
		stuck_time = 0.0

	if stuck_time > 1.5 and not unstucking:
		unstucking = true
		unstuck_time = 1.1
		stuck_time = 0.0

	if unstucking:
		unstuck_time -= delta
		ai_throttle = 1.25
		ai_brake = 0.0

		var escape_direction := target_car.global_position - global_position
		escape_direction.y = 0.0
		if escape_direction.length() > 0.1:
			var escape_angle := my_forward.signed_angle_to(
				escape_direction.normalized(),
				Vector3.UP
			)
			ai_steer = clampf(escape_angle * 4.5, -1.0, 1.0)

		if unstuck_time <= 0.0:
			unstucking = false
