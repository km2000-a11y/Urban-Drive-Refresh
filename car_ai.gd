class_name CarAI
extends RefCounted
## Driver AI for CarController.
##
## Usage (in CarController):
##     var ai: CarAI = null
##     func _update_ai_inputs(delta: float) -> void:
##         if ai == null:
##             ai = CarAI.new(self)
##         ai.update(delta)
##
## CarAI only WRITES these CarController fields each physics tick:
##     ai_throttle, ai_brake, ai_steer, ai_wants_nitro,
##     reversing / current_gear (only while recovering from being stuck),
##     current_wp (the single place waypoints are advanced),
##     ai_overtake_offset, ai_overtake_side

# ----------------------------------------------------------------------------
# TUNING
# ----------------------------------------------------------------------------
## Max lateral acceleration (m/s^2) at grip_multiplier 1.0. Lower = more cautious in corners.
const BASE_LAT_ACCEL := 16.0
const MIN_CORNER_MS := 11.0          # never plan below ~40 km/h, even in hairpins
const BRAKE_MARGIN := 0.85           # plan with 85% of the car's real braking power
const ENVELOPE_RANGE := 400.0        # metres of track the braking planner looks at
const ENVELOPE_POINTS := 14          # max waypoints the planner looks at
const REACH_RADIUS := 10.0           # counts a waypoint as reached inside this radius
const PASS_MAX_DIST := 26.0          # max distance to allow half-plane pass advance (avoids hairpin skips)

const LOOKAHEAD_MIN := 9.0
const LOOKAHEAD_MAX := 42.0
const LOOKAHEAD_TIME := 0.5          # seconds of travel added to the lookahead
const LINE_BIAS := 1.0               # metres toward the inside of a corner (0 disables)

const SCAN_INTERVAL := 0.1
const SCAN_RADIUS := 70.0
const ROOM_PROBE := 7.0              # how far the side wall probes reach
const ROOM_CLEARANCE := 1.4          # keep this far from a wall

const BLOCK_RANGE := 45.0
const BLOCK_WIDTH := 2.6             # lateral half-width counted as "in my lane"
const CAR_LENGTH := 4.6
const OVERTAKE_OFFSET := 3.4         # lateral metres to pull out
const OVERTAKE_MIN_ROOM := 4.5       # side must have at least this much room to start
const OFFSET_RATE := 3.5             # m/s the lane offset can change
const OVERTAKE_MIN_CORNER_DIST := 45.0

const NITRO_MIN_STRAIGHT := 160.0    # metres of clear road before nitro is considered

const STUCK_SPEED_KMH := 4.0
const STUCK_TIME := 1.2

## +-4% pace nudge toward the player. Set to 0.0 to disable rubber-banding.
const RUBBER_BAND := 0.04

## Physics mask for the wall probes. Set to your track/wall layers if you want it tighter.
var wall_mask: int = 0xFFFFFFFF

# ----------------------------------------------------------------------------
# DRIVER PERSONALITY
# ----------------------------------------------------------------------------
var skill := 1.0           # 0.70..1.05: scales cornering speed and braking confidence
var aggression := 0.5      # 0..1: earlier overtakes, more nitro
var line_pref := 0.0       # metres, constant lateral preference

# ----------------------------------------------------------------------------
# STATE
# ----------------------------------------------------------------------------
var car: CarController

var _inited := false
var _path_first_id := 0

# Path cache (built once per track)
var _pos := PackedVector3Array()
var _dir := PackedVector3Array()        # direction waypoint i -> i+1 (flat, normalised)
var _seg_len := PackedFloat32Array()    # length of segment i -> i+1
var _curv := PackedFloat32Array()       # smoothed curvature at waypoint i (1/m)
var _turn := PackedFloat32Array()       # +1 left turn, -1 right turn
var _corner_ms := PackedFloat32Array()  # max sensible speed through waypoint i

# Neighbours (refreshed at SCAN_INTERVAL)
var _neigh: Array = []
var _neigh_vel: Array = []
var _prev_pos := {}
var _scan_timer := 0.0
var _scan_elapsed := 0.0
var _room_left := ROOM_PROBE
var _room_right := ROOM_PROBE
var _player: CarController = null

# Lane / overtaking
var _offset := 0.0
var _side := 0.0
var _hold_timer := 0.0
var _extend_budget := 0.0
var _follow_cap_ms := INF
var _emergency := false

# Speed & steering control
var _corner_dist := INF
var _braking := false
var _look_idx := 0
var _smooth_steer := 0.0
var _last_err := 0.0

# Nitro
var _nitro_roll := 0.0
var _was_straight := false

# Stuck recovery
var _stuck_time := 0.0
var _unstuck_left := 0.0
var _unstuck_steer := 0.0
var _unstuck_count := 0
var _unstuck_cooldown := 0.0
var _free_time := 0.0


func _init(p_car: CarController) -> void:
	car = p_car


## Optional: call before the first update() to set the driver's character yourself.
func set_driver(p_skill: float, p_aggression: float, p_line_pref: float = 0.0) -> void:
	skill = clampf(p_skill, 0.7, 1.05)
	aggression = clampf(p_aggression, 0.0, 1.0)
	line_pref = clampf(p_line_pref, -2.0, 2.0)
	_inited = true
	_scan_timer = randf() * SCAN_INTERVAL
	_nitro_roll = randf()


# ----------------------------------------------------------------------------
# MAIN TICK
# ----------------------------------------------------------------------------
func update(delta: float) -> void:
	if delta <= 0.0 or car == null or not is_instance_valid(car):
		return

	var wps := car.waypoints
	var n := wps.size()
	if n < 3:
		_fallback()
		return

	if not _inited:
		set_driver(randf_range(0.92, 1.0), randf_range(0.25, 0.9), randf_range(-0.5, 0.5))

	var first_id := _first_wp_id(wps)
	if _pos.size() != n or _path_first_id != first_id:
		_build_path()

	if _pos.size() < 3:
		_fallback()
		return

	car.current_wp = clampi(car.current_wp, 0, _pos.size() - 1)

	if _unstuck_left > 0.0:
		_run_unstuck(delta)
		return

	# Neighbour scan at SCAN_INTERVAL (10 Hz default)
	_scan_timer -= delta
	_scan_elapsed += delta
	if _scan_timer <= 0.0:
		_scan_timer = SCAN_INTERVAL
		_scan(_scan_elapsed)
		_scan_elapsed = 0.0

	_advance_waypoint()

	var forward := -car.transform.basis.z
	forward.y = 0.0
	forward = forward.normalized() if forward.length_squared() > 0.0001 else Vector3(0.0, 0.0, -1.0)

	var right := car.transform.basis.x
	right.y = 0.0
	right = right.normalized() if right.length_squared() > 0.0001 else Vector3.RIGHT

	var speed_kmh := maxf(car.current_speed, 0.0)
	var speed_ms := speed_kmh / 3.6

	# 1. Speed envelope from upcoming corners
	var diff_mult := clampf(Global.ai_throttle_mult(), 0.5, 1.1)
	var rubber := _rubber_band()
	var env_ms := _speed_envelope()

	# 2. Traffic: follow or overtake
	var blocker := _find_blocker(forward, right)
	_update_lane(delta, forward, right, blocker)

	# 3. Steering (pure pursuit with room-clamped lateral line)
	var look := clampf(speed_ms * LOOKAHEAD_TIME + LOOKAHEAD_MIN, LOOKAHEAD_MIN, LOOKAHEAD_MAX)
	var target := _lookahead_point(look)
	var seg_idx := (_look_idx - 1 + _pos.size()) % _pos.size()
	var seg_dir := _dir[seg_idx]
	var seg_right := Vector3(-seg_dir.z, 0.0, seg_dir.x).normalized()

	var corner_k := clampf(_curv[_look_idx] * 60.0, 0.0, 1.0)
	var raw_lat := _offset + line_pref * (1.0 - corner_k) - _turn[_look_idx] * corner_k * LINE_BIAS
	var max_left := maxf(_room_left - ROOM_CLEARANCE, 0.0)
	var max_right := maxf(_room_right - ROOM_CLEARANCE, 0.0)
	var lateral := clampf(raw_lat, -max_left, max_right)
	target += seg_right * lateral

	var to_t := target - car.global_position
	to_t.y = 0.0
	var dist_t := maxf(to_t.length(), 0.1)
	var err := forward.signed_angle_to(to_t / dist_t, Vector3.UP)  # + = target is left
	_last_err = err

	var max_yaw := _max_yaw(speed_kmh)
	var steer_target := 0.0
	if absf(err) > 1.2:
		steer_target = signf(err)
	else:
		var yaw_needed := 2.0 * maxf(speed_ms, 7.0) * sin(err) / maxf(dist_t, 4.0)
		steer_target = clampf(yaw_needed / max_yaw, -1.0, 1.0)

	var rate := lerpf(14.0, 7.0, clampf(speed_kmh / 250.0, 0.0, 1.0))
	_smooth_steer = lerpf(_smooth_steer, steer_target, clampf(delta * rate, 0.0, 1.0))

	# 4. Target speed
	var cap_kmh := car.top_speed_kmh
	if car.nitro_active:
		cap_kmh *= car.nitro_top_speed_multiplier
	cap_kmh *= minf(diff_mult, 1.0) * minf(1.0 + rubber, 1.0)

	var target_kmh := minf(env_ms * 3.6 * diff_mult * (1.0 + rubber), cap_kmh)
	target_kmh = minf(target_kmh, _follow_cap_ms * 3.6)
	if absf(err) > 1.7:
		target_kmh = minf(target_kmh, 25.0)

	# 5. Throttle / brake with hysteresis
	var e := target_kmh - speed_kmh
	var thr := 0.0
	var brk := 0.0

	if _braking:
		if e > -0.5:
			_braking = false
	elif e < -2.0:
		_braking = true

	if _emergency:
		_braking = true

	if _braking:
		brk = clampf(0.4 + (-e) / 20.0, 0.4, 1.0)
		if _emergency:
			brk = 1.0
	elif e > 1.0:
		if target_kmh >= cap_kmh * 0.98:
			thr = 1.0
		else:
			thr = clampf(0.3 + e * 0.12, 0.3, 1.0)
	else:
		thr = 0.2

	# Traction management: oversteery RWD cars ease off while turning hard
	if car.transmission == "Rear wheel drive" and car.oversteer_factor > 3.0 and thr > 0.5:
		var steer_load := absf(_smooth_steer)
		if steer_load > 0.35 and speed_kmh > 20.0:
			thr = lerpf(thr, 0.5, clampf((steer_load - 0.35) / 0.4, 0.0, 1.0))

	# 6. Nitro: evaluated once per qualifying straight
	var straight := (
		_corner_dist > NITRO_MIN_STRAIGHT
		and absf(err) < 0.12
		and not _emergency
		and _follow_cap_ms > 1.0e8
	)
	if straight and not _was_straight:
		_nitro_roll = randf()
	_was_straight = straight

	var chance := clampf(lerpf(0.35, 0.9, aggression) + maxf(rubber, 0.0) * 4.0, 0.0, 1.0)
	var reserve := 0 if aggression > 0.6 else 1
	car.ai_wants_nitro = (
		straight
		and car.nitro_bottles > reserve
		and _nitro_roll < chance
		and speed_kmh > 70.0
		and not car.shifting
	)

	# 7. Output
	car.ai_throttle = thr
	car.ai_brake = brk
	car.ai_steer = clampf(_smooth_steer, -1.0, 1.0)
	car.ai_overtake_offset = _offset
	car.ai_overtake_side = _side

	_check_stuck(delta, thr)


# ----------------------------------------------------------------------------
# PATH CACHE
# ----------------------------------------------------------------------------
func _first_wp_id(wps: Array) -> int:
	if wps.is_empty():
		return 0
	var first :Node3D= wps[0]
	return first.get_instance_id() if is_instance_valid(first) else 0


func _build_path() -> void:
	var wps := car.waypoints
	var n := wps.size()
	_path_first_id = _first_wp_id(wps)
	_pos.resize(n)
	_dir.resize(n)
	_seg_len.resize(n)
	_curv.resize(n)
	_turn.resize(n)
	_corner_ms.resize(n)

	var last := car.global_position
	for i in n:
		var node := wps[i] as Node3D
		if node != null and is_instance_valid(node):
			last = node.global_position
		_pos[i] = last

	for i in n:
		var d := _pos[(i + 1) % n] - _pos[i]
		d.y = 0.0
		var l := d.length()
		_seg_len[i] = l
		_dir[i] = d / l if l > 0.001 else Vector3(0.0, 0.0, -1.0)

	var raw := PackedFloat32Array()
	raw.resize(n)
	for i in n:
		var ip := (i - 1 + n) % n
		var inx := (i + 1) % n
		raw[i] = _curvature(_pos[ip], _pos[i], _pos[inx])
		_turn[i] = signf(_dir[ip].cross(_dir[i]).y)

	for i in n:
		var neigh_k := maxf(raw[(i - 1 + n) % n], raw[(i + 1) % n]) * 0.85
		_curv[i] = maxf(raw[i], neigh_k)
		_corner_ms[i] = _corner_speed(_curv[i])


## Menger curvature of three points in the XZ plane (1 / radius).
func _curvature(a: Vector3, b: Vector3, c: Vector3) -> float:
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var bc := Vector2(c.x - b.x, c.z - b.z)
	var ac := Vector2(c.x - a.x, c.z - a.z)
	var denom := ab.length() * bc.length() * ac.length()
	if denom < 0.001:
		return 0.0
	return 2.0 * absf(ab.cross(bc)) / denom


func _agility() -> float:
	return clampf(2.7 / maxf(car.wheelbase, 0.5), 0.75, 1.40)


func _corner_speed(k: float) -> float:
	var top_ms := car.top_speed_kmh / 3.6
	if k < 0.0005:
		return top_ms * 1.2

	var r := 1.0 / k
	var lat_accel := BASE_LAT_ACCEL * car.grip_multiplier / (1.0 + car.oversteer_factor * 0.012)
	var v_grip := sqrt(maxf(lat_accel * r, 0.0))

	var w0 := car.turn_speed * _agility() * 0.85
	var v_steer := r * w0 / (1.0 + r * w0 * 0.55 * 3.6 / 250.0)

	return clampf(minf(v_grip, v_steer) * skill, MIN_CORNER_MS, top_ms * 1.2)


func _max_yaw(speed_kmh: float) -> float:
	var f := lerpf(1.0, 0.45, clampf(speed_kmh / 250.0, 0.0, 1.0))
	if car.nitro_active:
		f *= 0.45
	return maxf(car.turn_speed * _agility() * f, 0.2)


# ----------------------------------------------------------------------------
# WAYPOINTS
# ----------------------------------------------------------------------------
## The only place current_wp is advanced for AI cars.
func _advance_waypoint() -> void:
	var n := _pos.size()
	var my := car.global_position
	for _i in 4:
		var idx := car.current_wp
		var incoming := _dir[(idx - 1 + n) % n]
		var to := _pos[idx] - my
		to.y = 0.0
		var dist := to.length()
		var reached := dist < REACH_RADIUS
		var facing_forward := (-car.transform.basis.z).dot(incoming) > 0.0

		var passed := (
			dist < PASS_MAX_DIST
			and incoming.dot(to) < 0.0
			and facing_forward
		)
		if passed or reached:
			car.current_wp = (idx + 1) % n
		else:
			break


func _lookahead_point(dist_ahead: float) -> Vector3:
	var n := _pos.size()
	var from := car.global_position
	var idx := car.current_wp
	var remaining := dist_ahead
	for _i in n:
		var to := _pos[idx]
		var seg := to - from
		seg.y = 0.0
		var l := seg.length()
		if l >= remaining and l > 0.001:
			_look_idx = idx
			return from + seg * (remaining / l)
		remaining -= l
		from = to
		idx = (idx + 1) % n
	_look_idx = idx
	return _pos[idx]


# ----------------------------------------------------------------------------
# SPEED PLANNING
# ----------------------------------------------------------------------------
func _speed_envelope() -> float:
	var n := _pos.size()
	var decel := maxf(car.brake_strength * 1.4 * BRAKE_MARGIN * lerpf(0.85, 1.0, skill), 1.0)
	var top_ms := car.top_speed_kmh / 3.6
	var my := car.global_position
	_corner_dist = INF

	var env := top_ms * 1.2

	var prev := (car.current_wp - 1 + n) % n
	if Vector2(_pos[prev].x - my.x, _pos[prev].z - my.z).length() < 25.0:
		env = minf(env, _corner_ms[prev])

	var dist := Vector2(_pos[car.current_wp].x - my.x, _pos[car.current_wp].z - my.z).length()
	for k in ENVELOPE_POINTS:
		var idx := (car.current_wp + k) % n
		var v_lim := _corner_ms[idx]
		env = minf(env, sqrt(maxf(v_lim * v_lim + 2.0 * decel * dist, 0.0)))
		if v_lim < top_ms * 0.85 and _corner_dist == INF:
			_corner_dist = dist
		dist += _seg_len[idx]
		if dist > ENVELOPE_RANGE:
			break
	return env


# ----------------------------------------------------------------------------
# NEIGHBOURS
# ----------------------------------------------------------------------------
func _scan(dt: float) -> void:
	_neigh.clear()
	_neigh_vel.clear()
	var tree := car.get_tree()
	if tree == null:
		return

	var found: Array = tree.get_nodes_in_group("cars")
	for t in tree.get_nodes_in_group("traffic"):
		if not found.has(t):
			found.append(t)

	var new_prev := {}
	var my := car.global_position
	var r2 := SCAN_RADIUS * SCAN_RADIUS

	for node in found:
		if node == car or not is_instance_valid(node):
			continue
		if node is CarController and not (node as CarController).is_ai:
			_player = node as CarController
		if not (node is Node3D):
			continue
		var n3 := node as Node3D
		var id := n3.get_instance_id()
		new_prev[id] = n3.global_position
		if n3.global_position.distance_squared_to(my) > r2:
			continue

		var v := Vector3.ZERO
		if n3 is CharacterBody3D:
			v = (n3 as CharacterBody3D).velocity
		elif n3 is RigidBody3D:
			v = (n3 as RigidBody3D).linear_velocity
		elif dt > 0.0 and _prev_pos.has(id):
			v = (n3.global_position - (_prev_pos[id] as Vector3)) / dt
		v.y = 0.0
		_neigh.append(n3)
		_neigh_vel.append(v)

	_prev_pos = new_prev
	_probe_room()


func _probe_room() -> void:
	var world := car.get_world_3d()
	if world == null:
		_room_left = ROOM_PROBE
		_room_right = ROOM_PROBE
		return
	var space := world.direct_space_state
	if space == null:
		_room_left = ROOM_PROBE
		_room_right = ROOM_PROBE
		return

	var right := car.transform.basis.x
	right.y = 0.0
	right = right.normalized() if right.length_squared() > 0.0001 else Vector3.RIGHT
	var origin := car.global_position + Vector3.UP * 0.8
	var exclude: Array[RID] = []
	if car is CollisionObject3D:
		exclude.append((car as CollisionObject3D).get_rid())

	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var q := PhysicsRayQueryParameters3D.create(
			origin, origin + right * s * ROOM_PROBE, wall_mask, exclude
		)
		var hit := space.intersect_ray(q)
		var room := ROOM_PROBE
		if not hit.is_empty():
			var p: Vector3 = hit["position"]
			room = origin.distance_to(p)
		if i == 0:
			_room_left = room
		else:
			_room_right = room


func _room(side: float) -> float:
	return _room_left if side < 0.0 else _room_right


func _find_blocker(forward: Vector3, right: Vector3) -> Dictionary:
	var best := {}
	var best_gap := INF
	for i in _neigh.size():
		var other = _neigh[i]
		if not is_instance_valid(other):
			continue
		var rel: Vector3 = (other as Node3D).global_position - car.global_position
		rel.y = 0.0
		var ahead := rel.dot(forward)
		if ahead < 1.0 or ahead > BLOCK_RANGE:
			continue
		var lat := rel.dot(right)
		if absf(lat) > BLOCK_WIDTH:
			continue
		var gap := ahead - CAR_LENGTH
		if gap < best_gap:
			best_gap = gap
			best = {"gap": gap, "lateral": lat, "vel": _neigh_vel[i]}
	return best


func _car_alongside(forward: Vector3, right: Vector3) -> bool:
	for other in _neigh:
		if not is_instance_valid(other):
			continue
		var rel: Vector3 = (other as Node3D).global_position - car.global_position
		rel.y = 0.0
		if absf(rel.dot(forward)) < 6.5 and absf(rel.dot(right)) < 3.6:
			return true
	return false


func _lane_free(side: float, forward: Vector3, right: Vector3) -> bool:
	var lane_lat := side * OVERTAKE_OFFSET
	var my_fwd_speed := maxf(car.velocity.dot(forward), 0.0)
	for i in _neigh.size():
		var other = _neigh[i]
		if not is_instance_valid(other):
			continue
		var rel: Vector3 = (other as Node3D).global_position - car.global_position
		rel.y = 0.0
		var ahead := rel.dot(forward)
		var other_fwd_speed := maxf((_neigh_vel[i] as Vector3).dot(forward), 0.0)
		var closing_from_behind := other_fwd_speed - my_fwd_speed
		var rear_window := -7.0 - maxf(closing_from_behind * 1.2, 0.0)
		if ahead < rear_window or ahead > 35.0:
			continue
		if absf(rel.dot(right) - lane_lat) < 2.8:
			return false
	return true


# ----------------------------------------------------------------------------
# LANE: FOLLOW OR OVERTAKE
# ----------------------------------------------------------------------------
func _update_lane(delta: float, forward: Vector3, right: Vector3, blocker: Dictionary) -> void:
	_follow_cap_ms = INF
	_emergency = false
	_hold_timer = maxf(_hold_timer - delta, 0.0)

	var my_ms := maxf(car.velocity.dot(forward), 0.0)

	if _side != 0.0 and _extend_budget > 0.0 and _car_alongside(forward, right):
		_hold_timer = maxf(_hold_timer, 0.4)
		_extend_budget = maxf(_extend_budget - delta, 0.0)

	if not blocker.is_empty():
		var gap: float = blocker["gap"]
		var bvel: Vector3 = blocker["vel"]
		var b_ms := maxf(bvel.dot(forward), 0.0)
		var closing := my_ms - b_ms
		var ttc := INF
		if closing > 0.5:
			ttc = gap / closing

		var want_pass := (
			ttc < lerpf(2.2, 3.5, aggression)
			or (gap < lerpf(10.0, 20.0, aggression) and closing > -1.0)
		)
		if _side == 0.0 and _hold_timer <= 0.0 and want_pass \
				and _corner_dist > OVERTAKE_MIN_CORNER_DIST:
			_try_start_overtake(float(blocker["lateral"]), forward, right)

		if _side == 0.0 or absf(_offset) < 1.8:
			var desired_gap := 5.0 + my_ms * 0.35
			_follow_cap_ms = maxf(b_ms + clampf((gap - desired_gap) * 0.6, -8.0, 6.0), 0.0)
			if ttc < 0.8 or (gap < 2.0 and closing > 1.0):
				_emergency = true

	var desired := 0.0
	if _hold_timer > 0.0 and _side != 0.0:
		var mag := minf(OVERTAKE_OFFSET, maxf(_room(_side) - ROOM_CLEARANCE, 0.0))
		if mag < 1.2:
			_side = 0.0
			_hold_timer = 0.0
		else:
			desired = _side * mag
	else:
		_side = 0.0

	_offset = move_toward(_offset, desired, OFFSET_RATE * delta)


func _try_start_overtake(blocker_lateral: float, forward: Vector3, right: Vector3) -> void:
	var order: Array = [-1.0, 1.0] if blocker_lateral > 0.0 else [1.0, -1.0]
	for s in order:
		var side: float = s
		if _room(side) > OVERTAKE_MIN_ROOM and _lane_free(side, forward, right):
			_side = side
			_hold_timer = 1.2 + randf() * 0.8
			_extend_budget = 3.0
			return


# ----------------------------------------------------------------------------
# RUBBER BAND
# ----------------------------------------------------------------------------
func _rubber_band() -> float:
	if RUBBER_BAND <= 0.0:
		return 0.0
	var mode: String = Modes.mode
	if not (mode == "Normal Race" or mode == "Duel" or mode == "Elimination"):
		return 0.0
	if _player == null or not is_instance_valid(_player):
		return 0.0
	if _player.progress_idx < 0 or car.progress_idx < 0:
		return 0.0
	var span := maxf(float(_pos.size()) * 0.05, 3.0)
	var diff := car.get_race_progress() - _player.get_race_progress()
	return -clampf(diff / span, -1.0, 1.0) * RUBBER_BAND


# ----------------------------------------------------------------------------
# STUCK RECOVERY
# ----------------------------------------------------------------------------
func _check_stuck(delta: float, thr: float) -> void:
	if car.current_speed > 30.0:
		_free_time += delta
		if _free_time > 3.0:
			_unstuck_count = 0
	else:
		_free_time = 0.0

	if _unstuck_cooldown > 0.0:
		_unstuck_cooldown = maxf(_unstuck_cooldown - delta, 0.0)
		_stuck_time = 0.0
		return

	if thr > 0.35 and car.current_speed < STUCK_SPEED_KMH:
		_stuck_time += delta * (1.5 if car.was_wall_blocked else 1.0)
	else:
		_stuck_time = maxf(_stuck_time - delta * 2.0, 0.0)

	if _stuck_time > STUCK_TIME:
		_begin_unstuck()


func _begin_unstuck() -> void:
	_stuck_time = 0.0
	_free_time = 0.0
	_braking = false

	_offset = 0.0
	_side = 0.0
	_hold_timer = 0.0

	# Short reverse only.
	_unstuck_left = 0.6

	# Keep steering nearly straight.
	_unstuck_steer = 0.0

func _run_unstuck(delta: float) -> void:
	_unstuck_left -= delta

	# Check if we're already pointing roughly toward the next waypoint.
	var target_dir := _pos[car.current_wp] - car.global_position
	target_dir.y = 0.0

	if target_dir.length_squared() > 1.0:
		target_dir = target_dir.normalized()

		var forward := -car.transform.basis.z
		forward.y = 0.0
		forward = forward.normalized()

		# If we're not facing backwards anymore,
		# cancel recovery immediately.
		if forward.dot(target_dir) > 0.0:
			_unstuck_left = 0.0

	car.reversing = true
	car.current_gear = -1

	car.ai_throttle = 1.0
	car.ai_brake = 0.0
	car.ai_steer = 0.0
	car.ai_wants_nitro = false

	if _unstuck_left <= 0.0:
		car.reversing = false
		car.current_gear = 1

		_smooth_steer = 0.0
		_stuck_time = 0.0

		_unstuck_cooldown = 1.5

# ----------------------------------------------------------------------------
# MISC
# ----------------------------------------------------------------------------
func _fallback() -> void:
	car.ai_throttle = 0.5
	car.ai_brake = 0.0
	car.ai_steer = 0.0
	car.ai_wants_nitro = false


func debug_state() -> String:
	return "wp %d | off %.1f side %d | braking %s | corner %.0fm | stuck %.1f | skill %.2f agg %.2f" % [
		car.current_wp, _offset, int(_side), str(_braking),
		_corner_dist if _corner_dist != INF else -1.0, _stuck_time, skill, aggression
	]
