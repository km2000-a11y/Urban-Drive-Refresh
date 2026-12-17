class_name PoliceController
extends CarController

# =========================================================
# POLICE AI
#
# Roles (set by cop_chase_manager.gd):
#   0 CHASER      — closes in from behind and goes for the PIT:
#                   hits your rear quarter to spin you out.
#   1 INTERCEPTOR — races past on the predicted line, gets in
#                   front of you and brake-checks / cuts across.
#   2 BLOCKER     — mobile roadblock: stages far ahead, then
#                   swings across your path as you arrive.
#                   With `parked` it sits still across the road
#                   until you get close, then joins the chase.
#
# Every cop aims at where you WILL be (velocity prediction), follows
# the road (waypoints) when far away instead of driving into walls,
# and gets more reckless with `aggression` (0..1, raised with heat).
# =========================================================

@export var target_car: CarController
@export var police_role := 0
@export var aggression := 0.5
@export var parked := false               # stationary roadblock until the player arrives

@export var police_health: float = 100.0
@export var wreck_speed_threshold: float = 11.0   # relative m/s before a ram hurts a cop
var wrecked: bool = false

@export var spawn_yaw_degrees := 0.0
@export var match_player_direction_on_spawn := true
@export var face_target_on_spawn := false

# --- Tuning ---
const ROAD_FOLLOW_DISTANCE := 55.0   # further than this: follow the road, not a straight line
const ENGAGE_DISTANCE := 22.0        # closer than this: go for contact
const PIT_SPIN := 1.9                # rad/s given to a mid-weight car by a clean rear-quarter hit
const SIDE_SLAM_SPIN := 0.6
const BRAKE_CHECK_SPEED_KEPT := 0.8  # speed a mid-weight car keeps running into a cop's rear
const CONTACT_COOLDOWN := 1.3        # seconds between two hits from the same cop
const REGROUP_TIME := 1.1            # seconds a cop backs off after landing a hit
# How much heavier cars shrug hits off: effect = (cop mass / car mass) * this, clamped.
# Cop is 2050 kg: a 1,400 kg car takes full hits, a 2,900 kg SUV about half,
# the 3,500 kg Titan Max about 45%.
const WEIGHT_RESIST_SCALE := 0.75
const MIN_HIT_EFFECT := 0.35
const PARKED_WAKE_DISTANCE := 18.0

var _flank_side := 1.0
var _flank_timer := 0.0
var _smooth_steer := 0.0
var _contact_cooldown := 0.0
var _regroup_time := 0.0
var _damage_cooldown := 0.0


func _ready() -> void:
	_flank_side = -1.0 if (get_instance_id() % 2 == 0) else 1.0
	_flank_timer = randf_range(2.0, 4.0)

	await get_tree().process_frame
	if not is_inside_tree():
		return

	if match_player_direction_on_spawn and is_instance_valid(target_car):
		var p_fwd := -target_car.transform.basis.z
		p_fwd.y = 0.0
		if p_fwd.length_squared() > 0.0001:
			look_at(global_position + p_fwd.normalized(), Vector3.UP)
	elif face_target_on_spawn and is_instance_valid(target_car):
		var look_pos := Vector3(target_car.global_position.x, global_position.y, target_car.global_position.z)
		if global_position.distance_to(look_pos) > 0.01:
			look_at(look_pos, Vector3.UP)

	if not is_zero_approx(spawn_yaw_degrees):
		rotate_y(deg_to_rad(spawn_yaw_degrees))


func set_flank(side: float) -> void:
	_flank_side = signf(side) if side != 0.0 else 1.0


# =========================================================
# DRIVING
# =========================================================

func _update_ai_inputs(delta: float) -> void:
	if wrecked or not is_instance_valid(target_car):
		_set_inputs(0.0, 1.0, 0.0)
		return

	_contact_cooldown = maxf(_contact_cooldown - delta, 0.0)
	_regroup_time = maxf(_regroup_time - delta, 0.0)
	_damage_cooldown = maxf(_damage_cooldown - delta, 0.0)

	var to_player := target_car.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()

	# Parked roadblock: hold position, then pounce when the player arrives or slips past.
	if parked:
		var p_fwd := _flat(-target_car.global_transform.basis.z)
		var passed := to_player.dot(p_fwd) > 0.0 and distance < 40.0
		if distance < PARKED_WAKE_DISTANCE or passed:
			parked = false
			police_role = 0
		else:
			_set_inputs(0.0, 1.0, 0.0)
			return

	_flank_timer -= delta
	if _flank_timer <= 0.0:
		_flank_side *= -1.0
		_flank_timer = randf_range(2.0, 4.0)

	var my_fwd := _flat(-transform.basis.z)
	var p_fwd := _flat(-target_car.transform.basis.z)
	var p_right := Vector3.UP.cross(p_fwd).normalized()
	var p_vel := Vector3(target_car.velocity.x, 0.0, target_car.velocity.z)
	var p_speed := p_vel.length()
	var my_speed := Vector3(velocity.x, 0.0, velocity.z).length()

	# Where the player will be by the time we get there.
	var lead_time := clampf(distance / maxf(my_speed, 12.0), 0.0, 0.9 + aggression * 0.5)
	var predicted := target_car.global_position + p_vel * lead_time

	# Am I behind or in front of the player?
	var along := -to_player.dot(p_fwd)        # >0: I'm ahead of them
	var lateral := -to_player.dot(p_right)    # my side offset from their centre line

	var target := predicted
	var throttle := 1.0
	var brake := 0.0
	var striking := false

	if distance > ROAD_FOLLOW_DISTANCE and along < 0.0:
		# Far behind: follow the road so we don't plough into buildings, flat out.
		target = _road_point_ahead()
		throttle = 1.0 + _catch_up_boost(distance)
	elif _regroup_time > 0.0:
		# Just landed a hit: drop back and line up again instead of gluing on.
		target = target_car.global_position - p_fwd * 8.0 + p_right * (_flank_side * 4.0)
		throttle = 0.7
	else:
		match police_role:
			0:
				# CHASER — PIT: aim at the rear quarter on our flank side.
				if distance < ENGAGE_DISTANCE:
					striking = true
					target = predicted - p_fwd * 1.6 + p_right * (_flank_side * 0.6)
					throttle = 1.25 + aggression * 0.3
				else:
					target = predicted - p_fwd * 3.0 + p_right * (_flank_side * 2.0)
					throttle = 1.1 + _catch_up_boost(distance)

			1:
				# INTERCEPTOR — get past, then sit in front and brake-check / cut across.
				if along > 3.0 and along < 25.0 and absf(lateral) < 5.0:
					target = target_car.global_position + p_fwd * 7.0 + p_right * (-lateral * 0.5)
					# Ride just slower than the player so they run into us.
					var want := p_speed * (0.82 - aggression * 0.15)
					throttle = 0.9 if my_speed < want else 0.0
					brake = 0.35 if my_speed > want + 3.0 else 0.0
					striking = true
				else:
					var lead := clampf(p_speed * 1.4, 18.0, 55.0)
					target = predicted + p_fwd * lead + p_right * (_flank_side * 2.5)
					throttle = 1.2 + _catch_up_boost(distance) + aggression * 0.2

			2:
				# BLOCKER — stage well ahead, then swing across the player's lane.
				if along > 6.0 and distance < 45.0:
					target = target_car.global_position + p_fwd * 5.0 + p_right * (_flank_side * 1.0)
					throttle = 0.5
					brake = 0.4 if my_speed > p_speed * 0.6 else 0.0
					striking = true
				else:
					target = predicted + p_fwd * clampf(p_speed * 2.0 + 25.0, 30.0, 90.0)
					throttle = 1.25 + _catch_up_boost(distance)

	# Steering towards the target.
	var desired := _flat(target - global_position)
	if desired == Vector3.ZERO:
		desired = my_fwd
	var angle := my_fwd.signed_angle_to(desired, Vector3.UP)
	var steer_gain := 4.5 if striking else 3.6
	var raw_steer := clampf(angle * steer_gain, -1.0, 1.0)
	_smooth_steer = lerpf(_smooth_steer, raw_steer, clampf(delta * (12.0 if striking else 8.0), 0.0, 1.0))

	# Lift for very sharp turns so we don't spin out on our own.
	if absf(angle) > 1.4 and my_speed > 18.0:
		throttle = minf(throttle, 0.4)
		brake = maxf(brake, 0.25)

	var steer := _smooth_steer
	throttle = clampf(throttle, 0.0, 1.6)

	# Unstuck: reverse out, steering away, then re-aim.
	if avg_speed < 4.0 and throttle > 0.3:
		stuck_time += delta
	else:
		stuck_time = 0.0
	if stuck_time > 1.1 and not unstucking:
		unstucking = true
		unstuck_time = 0.9
		stuck_time = 0.0
	if unstucking:
		unstuck_time -= delta
		reversing = true          # same reverse gear the race AI uses (car_ai.gd)
		current_gear = -1
		throttle = 1.0
		brake = 0.0
		steer = -signf(angle) if angle != 0.0 else 1.0
		if unstuck_time <= 0.0:
			unstucking = false
			reversing = false
			current_gear = 1

	_set_inputs(throttle, brake, steer)


func _set_inputs(throttle: float, brake: float, steer: float) -> void:
	ai_throttle = throttle
	ai_brake = brake
	ai_steer = clampf(steer, -1.0, 1.0)


## Extra throttle when far away, so a good driver has to earn the gap.
func _catch_up_boost(distance: float) -> float:
	return clampf((distance - 40.0) / 250.0, 0.0, 0.35) * (0.6 + aggression)


## A point two waypoints ahead of us on the track, for road-following.
func _road_point_ahead() -> Vector3:
	var n := waypoints.size()
	if n < 2 or progress_idx < 0:
		return target_car.global_position
	return (waypoints[(progress_idx + 2) % n] as Node3D).global_position


func _flat(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length_squared() > 0.0001 else Vector3.ZERO


# =========================================================
# CONTACT: PIT, side slams, rams from the player
# =========================================================

func _on_car_contact(other_car: CarController) -> void:
	if wrecked or other_car != target_car:
		return

	# The player's speed against ours decides if this hit hurts us.
	take_player_hit(other_car)

	if _contact_cooldown > 0.0:
		return
	_contact_cooldown = CONTACT_COOLDOWN

	var p_fwd := _flat(-other_car.transform.basis.z)
	var p_right := Vector3.UP.cross(p_fwd).normalized()
	var offset := global_position - other_car.global_position
	var along := offset.dot(p_fwd)        # <0: we're behind their centre
	var side := offset.dot(p_right)       # which side we hit from
	var closing := (velocity - other_car.velocity).length()
	var strength := clampf(closing / 12.0, 0.4, 1.2) * (0.8 + aggression * 0.3)
	# Heavier cars get pushed around less.
	var effect := clampf(mass / maxf(other_car.mass, 1.0) * WEIGHT_RESIST_SCALE, MIN_HIT_EFFECT, 1.0)

	if along < -0.5 and absf(side) > 0.4:
		# Rear quarter: classic PIT, spins the rear away from us.
		other_car.apply_impact(signf(side) * PIT_SPIN * strength * effect, _kept(0.92, effect))
		_regroup_time = REGROUP_TIME
	elif absf(side) > absf(along):
		# Door-to-door slam.
		other_car.apply_impact(signf(side) * SIDE_SLAM_SPIN * strength * effect, _kept(0.94, effect))
		_regroup_time = REGROUP_TIME * 0.6
	elif along > 0.0:
		# They ran into the back of us (brake check / block).
		other_car.apply_impact(0.0, _kept(BRAKE_CHECK_SPEED_KEPT, effect))


## Speed kept after a hit: `base` at full effect, closer to 1.0 for heavy cars.
func _kept(base: float, effect: float) -> float:
	return 1.0 - (1.0 - base) * effect


func take_player_hit(player_car: CarController) -> void:
	if wrecked or _damage_cooldown > 0.0:
		return

	var relative_speed: float = (player_car.velocity - velocity).length()
	if relative_speed < wreck_speed_threshold:
		return
	_damage_cooldown = 0.4

	# Heavy cars hit much harder: a 3,500 kg truck does ~2.5x what a 1,400 kg car does.
	var weight_factor: float = pow(player_car.mass / maxf(mass, 1.0), 1.3)
	var damage: float = (relative_speed - wreck_speed_threshold) * weight_factor * 7.0
	if police_role == 2:
		damage *= 1.5          # blockers are side-on, easier to smash
	police_health -= damage

	if police_health <= 0.0:
		wreck_police_car(player_car)


func wreck_police_car(player_car: CarController) -> void:
	if wrecked:
		return
	wrecked = true

	var hit_dir: Vector3 = (global_position - player_car.global_position).normalized()
	velocity += hit_dir * 40.0
	velocity.y += 12.0
	_set_inputs(0.0, 1.0, 0.0)

	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)

	var tween: Tween = create_tween()
	tween.parallel().tween_property(self, "rotation:y", rotation.y + randf_range(8.0, 16.0), 1.5)
	tween.parallel().tween_property(self, "global_position:y", global_position.y + 2.0, 0.4)
	tween.tween_interval(2.5)
	tween.finished.connect(queue_free)
