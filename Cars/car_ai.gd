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
## Share of the tyres' grip (CarController.corner_grip()) to plan corners with. Lower = more cautious.
const CORNER_GRIP_SHARE := 0.85
const MIN_CORNER_MS := 11.0          # never plan below ~40 km/h, even in hairpins
const BRAKE_MARGIN := 0.85           # plan with 85% of the car's real braking power
const ENVELOPE_RANGE := 400.0        # metres of track the braking planner looks at
const ENVELOPE_POINTS := 14          # max waypoints the planner looks at
const CAR_HALF_WIDTH := 1.2          # m, with a little to spare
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
const QUEUE_SPEED := 3.0              # m/s: a racer ahead slower than this is stopped
const QUEUE_WAIT := 0.8               # s behind a stopped racer before driving round it
const QUEUE_CREEP := 6.0              # m/s while doing that
const STANDOFF_RANGE := 12.0          # m: a stopped commuter this close ahead can hold us up
const STANDOFF_CREEP_TIME := 2.5      # s of nudging past it before we look again
const LANE_HALF_WIDTH := 2.3       # a car this close to the target lane's centre fills it
const PASS_SPEED_MARGIN := 15.0     # m/s: a pass can add this much speed before a corner counts

const NITRO_MIN_STRAIGHT := 160.0    # metres of clear road before nitro is considered

## Path tracking: the car is always matched to the stretch of road it is really on,
## so a missed or skipped waypoint never makes it turn around and drive back.
const PROJECT_AHEAD := 160.0         # metres of road searched ahead for the car's real position
const PROJECT_MAX_DIST := 40.0       # further than this from the road = "lost", do a full search
const RESYNC_JUMP := 60.0            # a jump this big (respawn/teleport) also triggers a full search

## Wall whiskers: forward rays that see walls coming and steer/brake early.
const WHISKER_ANGLES := [-0.70, -0.32, 0.0, 0.32, 0.70]   # radians, + = left
const WHISKER_WEIGHTS := [0.55, 0.9, 0.0, 0.9, 0.55]
const WHISKER_MIN := 8.0
const WHISKER_MAX := 55.0
const WHISKER_TIME := 1.3            # seconds of travel the whiskers look ahead
const WALL_STEER_GAIN := 0.0         # angled-ray steering off: on narrow roads it made cars weave
const WALL_STOP_MARGIN := 5.0        # metres kept between the nose and a wall dead ahead

## Traffic safety (predictive, works in corners too)
const SAFE_RADIUS := 2.4             # closest approach that counts as a near miss
const THREAT_HORIZON := 2.6          # seconds ahead that are checked
const DODGE_GAIN := 0.9

## Traffic planner (see _plan_traffic()): picks a clear gap along the road early
const PLAN_RANGE := 160.0            # metres of road searched for slower traffic
const PLAN_TIME := 3.5               # react to cars we'd reach within this many seconds
const PLAN_LANES := [0.0, -0.8, 0.8, -1.6, 1.6, -2.4, 2.4, -3.2, 3.2, -4.0, 4.0, -4.8, 4.8]
const PLAN_CLEARANCE := 2.9          # metres wanted between car centres when passing
const PLAN_TOUCH := 2.2              # closer than this would scrape
const PLAN_RATE := 12.0              # m/s the aimed-at line moves across the road
const PLAN_CAR_RATE := 3.2           # m/s the car itself really manages, after PLAN_LAG
const PLAN_LAG := 0.25
const PLAN_STOP_GAP := 5.0           # metres kept behind a car that blocks every gap

const STUCK_SPEED_KMH := 4.0
const STUCK_TIME := 1.2

## Up to +25% pace for an AI behind the player. An AI ahead eases off by
## Global.AI_LEAD_EASE instead, and by up
## to Global.AI_LEASH once it is getting away.
## Set to 0.0 to disable rubber-banding.
const RUBBER_BAND := 0.25

## The field stays strung out around the player instead of bunching up or
## vanishing: the nearest opponent ahead eases off when it gets further than
## AHEAD_GAP away, the next one FIELD_GAP further on, and so on; LEASH_LENGTH
## metres beyond that it eases off fully. Behind the player it is the same with
## BEHIND_GAP: further back than that, a car chases.
const AHEAD_GAP := 160.0
const BEHIND_GAP := 15.0
const FIELD_GAP := 75.0
const LEASH_LENGTH := 200.0
const CHASE_RAMP := 60.0             # metres too far back at which a chase is flat out

## Catching an opponent takes a while: each one plans to lose its starting lead
## slowly, down to HOLD_LEAD metres at its own point in the race
## (car.ai_hold_laps). When the player closes in faster than that it speeds up,
## flat out from HOLD_RAMP metres short of the plan; it stops once they are
## HOLD_LOST ahead. PLAN_SLACK metres over the plan it starts to ease off.
const HOLD_LEAD := 35.0
const HOLD_RAMP := 60.0
const PLAN_SLACK := 100.0
const HOLD_LOST := 20.0
const DUEL_PUSH := 2.0                # a lone opponent has nobody to back it up, so it pushes harder
const PUSH_CORNER := 0.20            # extra cornering speed at full push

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
var _loop_len := 0.0                    # length of the whole lap
var _start_lead := -1.0                 # metres ahead of the player at the start (-1 = not known yet)
var _start_laps := 0.0                  # the player's progress then
var _between := 0                       # racers on the road between us and the player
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
var _queue_time := 0.0               # how long we've been stopped behind a stopped racer
var _emergency := false

# Traffic planner
var _plan_on := false
var _plan_lat := 0.0                 # chosen distance right of the road's centre line
var _plan_cap_ms := INF
var _my_lat := 0.0                   # where the car is now, right of the centre line

# Speed & steering control
var _corner_dist := INF
var _pass_corner_dist := INF   # next corner slow enough to matter for a pass
var _braking := false
var _look_idx := 0
var _smooth_steer := 0.0
var _last_err := 0.0

# Nitro
var _nitro_roll := 0.0
var _was_straight := false

# Path tracking
var _synced := false
var _last_sync_pos := Vector3.ZERO

# Walls / threats
var _whisk := PackedFloat32Array()   # hit distance per whisker (INF = clear)
var _whisk_len := WHISKER_MIN
var _wall_ahead := INF
var _threat_cap_ms := INF
var _standoff_time := 0.0            # how long a stopped commuter has held us at a standstill
var _standoff_creep := 0.0           # > 0 while nudging past it
var _dodge := 0.0
var _aim := Vector3.ZERO

# Sliding off a wall we're nosed into (see _wall_contact())
const WALL_SLIDE_HOLD := 0.6         # s to keep steering along the wall after contact
const WALL_SLIDE_KMH := 20.0         # speed while doing it
const LOS_HEIGHT := 0.3              # m above the car origin for the line-of-sight ray
const NO_PROGRESS_RESET := 8.0       # s without race progress before a car is put back on the line
var _best_progress := -INF
var _no_progress_time := 0.0
var _wall_slide_dir := Vector3.ZERO
var _wall_slide_left := 0.0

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
	var diff_mult := clampf(Global.AI_THROTTLE, 0.5, 1.1)
	var rubber := _rubber_band()
	var push := _fight_push()
	car.ai_push = push * (DUEL_PUSH if Modes.mode == "Duel" else 1.0)
	if push > 0.0:
		rubber = maxf(rubber, PUSH_CORNER * push)
	var env_ms := _speed_envelope()

	# 2. Traffic: follow or overtake
	var blocker := _find_blocker(forward, right)
	_threat_check(forward, right)
	_plan_cap_ms = _traffic_cap()
	_update_lane(delta, forward, right, blocker)
	_break_standoff(delta)

	# 3. Steering (pure pursuit with room-clamped lateral line)
	var look := clampf(speed_ms * LOOKAHEAD_TIME + LOOKAHEAD_MIN, LOOKAHEAD_MIN, LOOKAHEAD_MAX)
	if _plan_on:
		# Aim closer when we still have to move over: the car crosses the road faster.
		look = maxf(look * lerpf(1.0, 0.6, clampf(absf(_plan_lat - _my_lat) / 2.0, 0.0, 1.0)), LOOKAHEAD_MIN)
	var target := _lookahead_point(look)
	# Only aim at a point we can actually drive to in a straight line: in a
	# hairpin the lookahead point can sit behind the inside wall (Paris's last
	# turn), and aiming at it drove cars into the wall's corner.
	for shrink: float in [0.6, 0.35, 0.15]:
		if not _wall_between(car.global_position, target):
			break
		target = _lookahead_point(maxf(look * shrink, 2.0))
	var seg_idx := (_look_idx - 1 + _pos.size()) % _pos.size()
	var seg_dir := _dir[seg_idx]
	var seg_right := Vector3(-seg_dir.z, 0.0, seg_dir.x).normalized()

	var corner_k := clampf(_curv[_look_idx] * 60.0, 0.0, 1.0)
	var raw_lat := _offset + line_pref * (1.0 - corner_k) - _turn[_look_idx] * corner_k * LINE_BIAS
	var max_left := maxf(_room_left - ROOM_CLEARANCE, 0.0)
	var max_right := maxf(_room_right - ROOM_CLEARANCE, 0.0)
	var lateral := clampf(raw_lat, -max_left, max_right)
	if _plan_on:
		# Same limits, measured from the centre line like the plan itself.
		lateral = clampf(_offset, _my_lat - max_left, _my_lat + max_right)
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

	# Wall + traffic avoidance on top of the racing line
	steer_target = clampf(steer_target + _wall_steer() + _dodge, -1.0, 1.0)
	# Nose up against something at low speed: calmly drive round it toward the
	# side with more free space (no reversing unless that doesn't work).
	if _nose_blocked(speed_kmh):
		steer_target = _free_side()
	# Nose pressed against a wall the rays missed (they start above the 1.1 m
	# walls; e.g. the inside wall corner of Paris's last hairpin, which the
	# racing line clips). Steer along the wall toward where we're going
	# instead of pushing into it at full throttle and jamming everyone behind.
	var wall_n := _wall_contact()
	if wall_n != Vector3.ZERO and forward.dot(wall_n) < -0.25 and speed_kmh < 40.0:
		var along := wall_n.cross(Vector3.UP)
		if along.dot(to_t) < 0.0:
			along = -along
		_wall_slide_dir = along
		_wall_slide_left = WALL_SLIDE_HOLD
	if _wall_slide_left > 0.0:
		_wall_slide_left -= delta
		steer_target = clampf(forward.signed_angle_to(_wall_slide_dir, Vector3.UP) * 2.5, -1.0, 1.0)
	_aim = to_t / dist_t

	var rate := lerpf(14.0, 7.0, clampf(speed_kmh / 250.0, 0.0, 1.0))
	_smooth_steer = lerpf(_smooth_steer, steer_target, clampf(delta * rate, 0.0, 1.0))

	# 4. Target speed
	var cap_kmh := car.top_speed_kmh * (1.0 + CarController.AI_PUSH_TOP_SPEED * car.ai_push)
	if car.nitro_active:
		cap_kmh *= car.nitro_top_speed_multiplier
	cap_kmh *= minf(diff_mult, 1.0) * minf(1.0 + rubber, 1.0)

	var target_kmh := minf(env_ms * 3.6 * diff_mult * (1.0 + rubber), cap_kmh)
	target_kmh = minf(target_kmh, _follow_cap_ms * 3.6)
	target_kmh = minf(target_kmh, _threat_cap_ms * 3.6)
	target_kmh = minf(target_kmh, _plan_cap_ms * 3.6)
	target_kmh = minf(target_kmh, _wall_cap_ms() * 3.6)
	if absf(err) > 1.7:
		# Only happens after a real spin: turn round calmly at walking pace.
		target_kmh = minf(target_kmh, 25.0)
	if _wall_slide_left > 0.0:
		target_kmh = minf(target_kmh, WALL_SLIDE_KMH)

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
		and _threat_cap_ms > 1.0e8
		and _plan_cap_ms > 1.0e8
		and _wall_ahead > 80.0
	)
	if straight and not _was_straight:
		_nitro_roll = randf()
	_was_straight = straight

	var nitro_mult := clampf(Global.AI_NITRO_CHANCE, 0.0, 2.0)
	var chance := clampf(lerpf(0.35, 0.9, aggression) * nitro_mult + maxf(rubber, 0.0) * 4.0, 0.0, 1.0)
	chance *= clampf(1.0 + rubber * 8.0, 0.0, 1.0)      # no nitro while getting away
	var reserve := 0 if aggression > 0.6 or nitro_mult > 1.0 else 1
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
	_check_progress(delta)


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

	_loop_len = 0.0
	for i in n:
		var d := _pos[(i + 1) % n] - _pos[i]
		d.y = 0.0
		var l := d.length()
		_seg_len[i] = l
		_loop_len += l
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
	var lat_accel := CORNER_GRIP_SHARE * car.corner_grip() / (1.0 + car.oversteer_factor * 0.012)
	var v_grip := sqrt(maxf(lat_accel * r, 0.0))

	var w0 := car.turn_speed * _agility() * 0.85
	var v_steer := r * w0 / (1.0 + r * w0 * 0.55 * 3.6 / 250.0)

	var mult := skill * clampf(Global.AI_CORNER_SPEED, 0.7, 1.2)
	return clampf(minf(v_grip, v_steer) * mult, MIN_CORNER_MS, top_ms * 1.2)


func _max_yaw(speed_kmh: float) -> float:
	var f := lerpf(1.0, 0.45, clampf(speed_kmh / 250.0, 0.0, 1.0))
	if car.nitro_active:
		f *= 0.45
	return maxf(car.turn_speed * _agility() * f, 0.2)


# ----------------------------------------------------------------------------
# WAYPOINTS
# ----------------------------------------------------------------------------
## The only place current_wp is advanced for AI cars.
## First the car is matched to the road it is really on (never backwards), then the
## usual reached / passed checks run. A target behind the car can't survive this,
## so the car never U-turns to chase a waypoint it already went past.
func _advance_waypoint() -> void:
	var n := _pos.size()
	var my := car.global_position
	if not _synced or my.distance_to(_last_sync_pos) > RESYNC_JUMP:
		_full_sync()
	else:
		_project_forward()
	_last_sync_pos = my
	for _i in 4:
		var idx := car.current_wp
		var incoming := _dir[(idx - 1 + n) % n]
		var to := _pos[idx] - my
		to.y = 0.0
		var dist := to.length()
		var reached := dist < REACH_RADIUS and _way_clear(_pos[(idx + 1) % n])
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


## Distance from p to segment a-b in the ground plane, and how far along it (0..1).
func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> Vector2:
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var ap := Vector2(p.x - a.x, p.z - a.z)
	var l2 := ab.length_squared()
	var t := 0.0 if l2 < 0.0001 else clampf(ap.dot(ab) / l2, 0.0, 1.0)
	return Vector2((ap - ab * t).length(), t)


func _heading() -> Vector3:
	var v := car.velocity
	v.y = 0.0
	if v.length() > 3.0:
		return v.normalized()
	var f := -car.transform.basis.z
	f.y = 0.0
	return f.normalized() if f.length_squared() > 0.0001 else Vector3(0.0, 0.0, -1.0)


## Whole-track search (race start, respawn, or after getting badly lost).
## Picks the closest stretch of road that runs the way the car is pointing.
func _full_sync() -> void:
	var n := _pos.size()
	var my := car.global_position
	var fwd := -car.transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3(0.0, 0.0, -1.0)
	var best := -1
	var best_score := INF
	for i in n:
		var r := _seg_dist(my, _pos[i], _pos[(i + 1) % n])
		var score := r.x
		if _dir[i].dot(fwd) < 0.0:
			score += 60.0          # a road running the other way is very unlikely to be ours
		if score < best_score:
			best_score = score
			best = i
	if best >= 0:
		car.current_wp = (best + 1) % n
	_synced = true


## Normal tick: move current_wp forward once the car has really driven past it.
## "Past" = beyond the waypoint's crossing line AND closer to the next stretch of road
## than to the one leading into it. Unlike a plain distance limit this also catches
## waypoints missed by running wide, and unlike a nearest-segment search it can't
## jump ahead to a far stretch of road that merely passes close by.
func _project_forward() -> void:
	var n := _pos.size()
	var my := car.global_position
	for _k in 6:
		var idx := car.current_wp
		var prev := (idx - 1 + n) % n
		var nxt := (idx + 1) % n
		var cross := (_dir[prev] + _dir[idx]).normalized() if (_dir[prev] + _dir[idx]).length_squared() > 0.01 else _dir[prev]
		var rel := my - _pos[idx]
		rel.y = 0.0
		var beyond := rel.dot(cross) > 0.0
		if not beyond:
			break
		var d_cur := _seg_dist(my, _pos[prev], _pos[idx]).x
		var d_next := _seg_dist(my, _pos[idx], _pos[nxt]).x
		if d_next <= d_cur + 1.0:
			car.current_wp = nxt
		else:
			break
	# Badly lost (spun off far, pushed off the road)? Re-find the road.
	var p2 := (car.current_wp - 1 + n) % n
	var d_now := _seg_dist(my, _pos[p2], _pos[car.current_wp]).x
	if d_now > PROJECT_MAX_DIST:
		var d_after := _seg_dist(my, _pos[car.current_wp], _pos[(car.current_wp + 1) % n]).x
		if d_after > PROJECT_MAX_DIST:
			_full_sync()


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
	_pass_corner_dist = INF
	var pass_ms := minf(top_ms * 0.85, maxf(car.current_speed, 0.0) / 3.6 + PASS_SPEED_MARGIN)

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
		if v_lim < pass_ms and _pass_corner_dist == INF:
			_pass_corner_dist = dist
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
		if node == car or not is_instance_valid(node) or car.knocked.has(node.get_instance_id()):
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
	_count_between(tree.get_nodes_in_group("cars"))
	_probe_room()
	_plan_traffic(tree)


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

	# Forward whiskers (cars are ignored here; traffic has its own logic)
	var fwd := -car.transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3(0.0, 0.0, -1.0)
	var spd := car.velocity.length()
	_whisk_len = clampf(spd * WHISKER_TIME + WHISKER_MIN, WHISKER_MIN, WHISKER_MAX)
	_whisk.resize(WHISKER_ANGLES.size())
	_wall_ahead = INF
	for w in WHISKER_ANGLES.size():
		var ang: float = WHISKER_ANGLES[w]
		var dir := fwd.rotated(Vector3.UP, ang)
		if absf(ang) < 0.01 and _aim != Vector3.ZERO:
			# The "dead ahead" ray follows the racing line, so the outside wall of a
			# bend the car is about to turn through doesn't count as a wall ahead.
			dir = _aim
		var reach := _whisk_len * (1.0 if absf(ang) < 0.01 else lerpf(0.85, 0.6, absf(ang)))
		var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * reach, wall_mask, exclude)
		var hit := space.intersect_ray(q)
		var d := INF
		if not hit.is_empty() and not _is_vehicle(hit.get("collider")):
			var hp: Vector3 = hit["position"]
			var nrm: Vector3 = hit.get("normal", Vector3.UP)
			if absf(nrm.y) < 0.6:          # ramps and kerbs are not walls
				d = origin.distance_to(hp) / reach
		_whisk[w] = d
		if absf(ang) < 0.01 and d != INF:
			_wall_ahead = d * reach


## True if a track wall blocks the straight line between two points, checked
## at bumper height (the wall rays in _probe_room() start above the walls).
func _wall_between(from: Vector3, to: Vector3) -> bool:
	var world := car.get_world_3d()
	if world == null or world.direct_space_state == null:
		return false
	var a := Vector3(from.x, car.global_position.y + LOS_HEIGHT, from.z)
	var b := Vector3(to.x, a.y, to.z)
	var q := PhysicsRayQueryParameters3D.create(a, b, wall_mask, [car.get_rid()])
	var hit := world.direct_space_state.intersect_ray(q)
	if hit.is_empty() or _is_vehicle(hit.get("collider")):
		return false
	return absf((hit.get("normal", Vector3.UP) as Vector3).y) < 0.6   # kerbs/ramps aren't walls


## True if the whole width of the car could drive straight to a point. In a tight
## bend (the first one in Split) a waypoint is "reached" while the inside wall still
## hides the next one; aiming at that one wedged cars on the corner of the wall.
func _way_clear(to: Vector3) -> bool:
	var ahead := to - car.global_position
	ahead.y = 0.0
	if ahead.length_squared() < 1.0:
		return true
	var side := Vector3(-ahead.z, 0.0, ahead.x).normalized() * CAR_HALF_WIDTH
	return not _wall_between(car.global_position + side, to + side) \
			and not _wall_between(car.global_position - side, to - side)


## Average flat normal of the walls the car is touching right now (ZERO if none).
## Cars, traffic and floors don't count.
func _wall_contact() -> Vector3:
	var sum := Vector3.ZERO
	for i in car.get_slide_collision_count():
		var col := car.get_slide_collision(i)
		var nrm := col.get_normal()
		if absf(nrm.y) > 0.7 or _is_vehicle(col.get_collider()):
			continue
		nrm.y = 0.0
		sum += nrm.normalized()
	return sum.normalized() if sum.length_squared() > 0.0001 else Vector3.ZERO


func _nose_blocked(speed_kmh: float) -> bool:
	return _wall_ahead < WALL_STOP_MARGIN + 2.0 and speed_kmh < 15.0


## +1 = more room on the left, -1 = more room on the right (from the angled whiskers).
func _free_side() -> float:
	if _whisk.size() < 5:
		return 1.0 if _room_left >= _room_right else -1.0
	var l := minf(_whisk[3], _whisk[4])
	var r := minf(_whisk[0], _whisk[1])
	if is_equal_approx(l, r):
		return 1.0 if _room_left >= _room_right else -1.0
	return 1.0 if l > r else -1.0


func _is_vehicle(o) -> bool:
	if o == null or not (o is Node):
		return false
	var nd := o as Node
	return nd.is_in_group("cars") or nd.is_in_group("traffic") or nd.is_in_group("ramps") \
			or nd is CharacterBody3D or nd is RigidBody3D


## Steering correction from the whiskers and the side probes (+ = left).
func _wall_steer() -> float:
	var s := 0.0
	for w in _whisk.size():
		var d: float = _whisk[w]
		if d == INF:
			continue
		var ang: float = WHISKER_ANGLES[w]
		var urgency := (1.0 - d) * (1.0 - d)
		if absf(ang) < 0.01:
			# Wall dead ahead: turn toward the side with more room.
			var side := 1.0 if _room_left >= _room_right else -1.0
			s += side * urgency * 0.8
		else:
			s -= signf(ang) * urgency * float(WHISKER_WEIGHTS[w])
	# Side probes: never rub a wall
	if _room_left < ROOM_CLEARANCE:
		s -= (ROOM_CLEARANCE - _room_left) / ROOM_CLEARANCE * 0.7
	if _room_right < ROOM_CLEARANCE:
		s += (ROOM_CLEARANCE - _room_right) / ROOM_CLEARANCE * 0.7
	return clampf(s * WALL_STEER_GAIN, -1.0, 1.0)


## Speed that still lets the car stop before a wall straight ahead.
func _wall_cap_ms() -> float:
	if _wall_ahead == INF:
		return INF
	var decel := maxf(car.brake_strength * 1.4 * BRAKE_MARGIN, 1.0)
	var room := maxf(_wall_ahead - WALL_STOP_MARGIN, 0.0)
	# A wall ahead is normal at a bend; the corner planner already handles those.
	# This cap only bites when the wall is closer than the bend logic expects.
	if _wall_ahead < WALL_STOP_MARGIN + 2.0:
		return 3.0                         # nose at a wall: creep and turn, don't push
	return maxf(sqrt(2.0 * decel * room), MIN_CORNER_MS * 0.6)


## Predict near-misses with every nearby car or traffic vehicle (closest point of
## approach over the next few seconds) and slow down / sidestep before contact.
func _threat_check(forward: Vector3, right: Vector3) -> void:
	_threat_cap_ms = INF
	var dodge := 0.0
	var my_v := car.velocity
	my_v.y = 0.0
	var my_fwd := maxf(my_v.dot(forward), 0.0)
	for i in _neigh.size():
		var other = _neigh[i]
		if not is_instance_valid(other):
			continue
		var p: Vector3 = (other as Node3D).global_position - car.global_position
		p.y = 0.0
		if p.dot(forward) < -1.0 or not _gives_way_to(other):
			continue                       # behind us: their job to avoid us
		var v: Vector3 = (_neigh_vel[i] as Vector3) - my_v
		var vv := v.length_squared()
		var tca := 0.0 if vv < 0.01 else clampf(-p.dot(v) / vv, 0.0, THREAT_HORIZON)
		var miss := (p + v * tca).length()
		if miss > SAFE_RADIUS or (tca <= 0.0 and p.length() > SAFE_RADIUS * 1.6):
			continue
		# How much forward speed we can keep and still not reach them.
		var other_fwd := maxf((_neigh_vel[i] as Vector3).dot(forward), 0.0)
		var gap := maxf(p.dot(forward) - CAR_LENGTH, 0.0)
		var decel := maxf(car.brake_strength * 1.4 * BRAKE_MARGIN, 1.0)
		var safe := sqrt(other_fwd * other_fwd + 2.0 * decel * gap)
		var sev := 1.0 - clampf(tca / THREAT_HORIZON, 0.0, 1.0)
		_threat_cap_ms = minf(_threat_cap_ms, lerpf(my_fwd, safe, clampf(sev * 1.5, 0.0, 1.0)))
		if tca < 0.7 and gap < 6.0:
			_emergency = true
		# sidestep away from where they will be, if there is room
		var lat := (p + v * tca).dot(right)
		var away := -signf(lat) if absf(lat) > 0.05 else (1.0 if _room_left > _room_right else -1.0)
		if (away > 0.0 and _room_left > OVERTAKE_MIN_ROOM * 0.6) or (away < 0.0 and _room_right > OVERTAKE_MIN_ROOM * 0.6):
			dodge += away * sev * DODGE_GAIN * (1.0 - clampf(miss / SAFE_RADIUS, 0.0, 1.0))
	_dodge = clampf(dodge, -0.6, 0.6)


## Right of way between racers: we give way only to a car that is ahead of us
## on the track. Before this, two cars in a tight bend (e.g. the last hairpin
## in Paris) could each see the other "ahead" and both stop to follow it,
## forever. Now exactly one of any pair waits. Traffic, props and cars with no
## track progress are always treated as obstacles.
func _gives_way_to(other) -> bool:
	if not (other is CarController):
		return true
	var o := other as CarController
	var n := car.waypoints.size()
	if n < 2 or o.waypoints.size() != n or o.progress_idx < 0 or car.progress_idx < 0:
		return true
	# Physical order along the lap, so a lapped car in front still counts as in front.
	var d := fposmod(o.get_race_progress() - car.get_race_progress() + n * 0.5, float(n)) - n * 0.5
	if absf(d) > 0.05:
		return d > 0.0
	return o.get_instance_id() < car.get_instance_id()   # dead level: fixed tie-break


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
		if ahead < 1.0 or ahead > BLOCK_RANGE or not _gives_way_to(other):
			continue
		if (other as Node).is_in_group("traffic"):
			continue                       # _plan_traffic() deals with those
		var lat := rel.dot(right)
		if absf(lat) > BLOCK_WIDTH:
			# In a corner the car ahead sits off our nose but on our line: check that too.
			if _aim == Vector3.ZERO:
				continue
			var aim_r := Vector3(-_aim.z, 0.0, _aim.x)
			if absf(rel.dot(aim_r)) > BLOCK_WIDTH or rel.dot(_aim) < 1.0:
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
		if absf(rel.dot(right) - lane_lat) < LANE_HALF_WIDTH:
			return false
	return true


# ----------------------------------------------------------------------------
# TRAFFIC PLANNER
# ----------------------------------------------------------------------------
var _obstacles: Array[Dictionary] = []   # {s, lat, side_v, speed}: s = metres ahead along the road

## Commuters drive at 40-60 km/h, so a racer doing 200 closes on them at 40 m/s.
## This looks a few seconds down the road (following its bends, not the car's
## nose), works out where each commuter will be when we get there, and picks the
## part of the road with the most room, early enough to move over smoothly.
func _plan_traffic(tree: SceneTree) -> void:
	_plan_on = false
	_obstacles.clear()
	var n := _pos.size()
	if n < 3:
		return
	var my := car.global_position
	var first := (car.current_wp - 1 + n) % n
	var my_s := (my - _pos[first]).dot(_dir[first])
	_my_lat = (my - _pos[first]).dot(_right_of(first))
	var speed := maxf(car.velocity.length(), 1.0)
	var reach := clampf(speed * PLAN_TIME, 30.0, PLAN_RANGE)

	for node in tree.get_nodes_in_group("traffic"):
		var other := node as CharacterBody3D
		if other == null or other == car or car.knocked.has(other.get_instance_id()) or other.global_position.distance_squared_to(my) > reach * reach:
			continue
		# Which stretch of road ahead is it on?
		var best_d := INF
		var hit := {}
		var walked := -my_s
		var i := first
		while walked < reach:
			var rel := other.global_position - _pos[i]
			rel.y = 0.0
			var along := rel.dot(_dir[i])
			var lat := rel.dot(_right_of(i))
			var over := maxf(maxf(-along, along - _seg_len[i]), 0.0)
			var d := over + absf(lat)
			if over < 3.0 and d < best_d:
				best_d = d
				var v := other.velocity
				hit = {"s": walked + along, "lat": lat, "side_v": v.dot(_right_of(i)), "speed": maxf(v.dot(_dir[i]), 0.0)}
			walked += _seg_len[i]
			i = (i + 1) % n
			if i == first:
				break
		if best_d > 9.0 or float(hit["s"]) < -CAR_LENGTH:
			continue
		var closing := maxf(speed - float(hit["speed"]), 0.5)
		hit["t"] = maxf(float(hit["s"]) - CAR_LENGTH, 0.0) / closing
		if float(hit["t"]) < PLAN_TIME:
			_obstacles.append(hit)
	if _obstacles.is_empty():
		return

	# Racers right beside us: don't move over into them.
	var beside := PackedFloat32Array()
	var fwd := _dir[first]
	for other in _neigh:
		if not is_instance_valid(other) or not (other is CarController):
			continue
		var rel: Vector3 = (other as Node3D).global_position - my
		if absf(rel.dot(fwd)) < CAR_LENGTH + 2.0:
			beside.append(_my_lat + rel.dot(_right_of(first)))

	var lo := _my_lat - maxf(_room_left - ROOM_CLEARANCE, 0.0)
	var hi := _my_lat + maxf(_room_right - ROOM_CLEARANCE, 0.0)
	var best_cost := INF
	for lane: float in PLAN_LANES:
		var x := clampf(lane, lo, hi)
		var cost := absf(x) * 0.05 + absf(x - _offset) * 0.12
		for o in _obstacles:
			var t: float = o["t"]
			var gap := absf(x - _lat_at(o))
			var weight := 1.0 / (0.4 + t)
			if gap < PLAN_CLEARANCE:
				cost += (PLAN_CLEARANCE - gap) * 2.0 * weight
			if gap < PLAN_TOUCH:
				cost += 12.0 * weight
			# Can't get there before we reach it.
			if absf(x - _my_lat) > _sideways_reach(t) + 0.5:
				cost += 4.0 * weight
			# Don't cut across its nose to get to the far side.
			if t < 1.5 and (_lat_at(o) - _my_lat) * (x - _lat_at(o)) > 0.0:
				cost += 8.0 * weight
		for b in beside:
			if absf(x - b) < PLAN_TOUCH + 0.2 or (b - _my_lat) * (x - b) > 0.0:
				cost += 15.0
		if cost < best_cost:
			best_cost = cost
			_plan_lat = x
	_plan_on = true


## A commuter stops for a racer in front of it and the racer stops for the
## commuter, so in a tight bend, where both sit at an angle, they could wait for
## each other for good. After QUEUE_WAIT seconds the racer nudges its way past.
func _break_standoff(delta: float) -> void:
	_standoff_creep = maxf(_standoff_creep - delta, 0.0)
	if _standoff_creep <= 0.0:
		# The caps flicker from tick to tick, so go by how long we've really stood here.
		if car.current_speed / 3.6 < QUEUE_SPEED and _stopped_commuter_near():
			_standoff_time += delta
		else:
			_standoff_time = maxf(_standoff_time - delta, 0.0)
		if _standoff_time < QUEUE_WAIT:
			return
		_standoff_time = 0.0
		_standoff_creep = STANDOFF_CREEP_TIME
	_threat_cap_ms = maxf(_threat_cap_ms, QUEUE_CREEP)
	_plan_cap_ms = maxf(_plan_cap_ms, QUEUE_CREEP)
	_emergency = false


func _stopped_commuter_near() -> bool:
	for i in _neigh.size():
		var other = _neigh[i]
		if not is_instance_valid(other) or not (other as Node).is_in_group("traffic") \
				or (_neigh_vel[i] as Vector3).length() > QUEUE_SPEED:
			continue
		var rel := (other as Node3D).global_position - car.global_position
		if rel.length() < STANDOFF_RANGE and rel.dot(-car.global_transform.basis.z) > 0.0:
			return true
	return false


func _right_of(i: int) -> Vector3:
	return Vector3(-_dir[i].z, 0.0, _dir[i].x)


## How far across the road the car can get in t seconds.
func _sideways_reach(t: float) -> float:
	return PLAN_CAR_RATE * maxf(t - PLAN_LAG, 0.0)


## Where across the road a commuter will be when we reach it (they swerve for a moment only).
func _lat_at(o: Dictionary) -> float:
	return clampf(float(o["lat"]) + float(o["side_v"]) * minf(float(o["t"]), 0.6), -5.5, 5.5)


## Speed limit for a commuter we can't get clear of in time: match it, don't hit it.
func _traffic_cap() -> float:
	if not _plan_on:
		return INF
	var decel := maxf(car.brake_strength * 1.4 * BRAKE_MARGIN, 1.0)
	var cap := INF
	for o in _obstacles:
		if float(o["s"]) < CAR_LENGTH * 0.5:
			continue                           # already level with it
		var there := _lat_at(o)
		# Where we'll be across the road by then, on the way to the chosen gap.
		var mine := move_toward(_my_lat, _plan_lat, _sideways_reach(float(o["t"])))
		if absf(mine - there) >= PLAN_TOUCH:
			continue
		var gap := maxf(float(o["s"]) - CAR_LENGTH - PLAN_STOP_GAP, 0.0)
		var u: float = o["speed"]
		cap = minf(cap, sqrt(u * u + 2.0 * decel * gap))
	return cap


# ----------------------------------------------------------------------------
# LANE: FOLLOW OR OVERTAKE
# ----------------------------------------------------------------------------
func _update_lane(delta: float, forward: Vector3, right: Vector3, blocker: Dictionary) -> void:
	_follow_cap_ms = INF
	_emergency = false
	_hold_timer = maxf(_hold_timer - delta, 0.0)

	var my_ms := maxf(car.velocity.dot(forward), 0.0)
	var queued := false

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
				and _pass_corner_dist > OVERTAKE_MIN_CORNER_DIST:
			_try_start_overtake(float(blocker["lateral"]), forward, right)

		if _side == 0.0 or absf(_offset) < 1.8:
			var desired_gap := 5.5 + my_ms * 0.42
			_follow_cap_ms = maxf(b_ms + clampf((gap - desired_gap) * 0.6, -8.0, 6.0), 0.0)
			if ttc < 1.1 or (gap < 3.0 and closing > 0.5):
				_emergency = true

		# Stuck in a queue behind a racer that crashed: go round it, slowly, even
		# where a normal pass wouldn't start. Following it means stopping for good.
		if b_ms < QUEUE_SPEED and gap < 10.0 and (my_ms < QUEUE_SPEED or _queue_time > QUEUE_WAIT):
			queued = true
			_queue_time += delta
			if _queue_time > QUEUE_WAIT:
				if _side == 0.0:
					_side = 1.0 if _room_right >= _room_left else -1.0
				_hold_timer = maxf(_hold_timer, 0.5)
				_follow_cap_ms = QUEUE_CREEP
				_emergency = false
	if not queued:
		_queue_time = 0.0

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

	if _plan_on:
		_offset = move_toward(_offset, _plan_lat, PLAN_RATE * delta)
		return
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
	var r := -clampf(diff / span, -1.0, 1.0)
	if r < 0.0:
		var ease_off := -r * clampf(Global.AI_LEAD_EASE, 0.0, RUBBER_BAND)   # ahead of the player
		var lead := diff / float(_pos.size()) * _loop_len
		var allowed := maxf(AHEAD_GAP + FIELD_GAP * _between, _planned_lead() + PLAN_SLACK)
		var away := clampf((lead - allowed) / LEASH_LENGTH, 0.0, 1.0)
		return -maxf(ease_off, away * Global.AI_LEASH)
	return r * RUBBER_BAND


## Metres this car means to be ahead of the player by now (0 once it gives way).
func _planned_lead() -> float:
	var until := car.ai_hold_laps * Global.AI_HOLD
	if until <= 0.0 or _pos.is_empty():
		return 0.0
	var player_laps := _player.get_race_progress() / float(_pos.size())
	if _start_lead < 0.0:
		_start_laps = player_laps
		_start_lead = maxf((car.get_race_progress() / float(_pos.size()) - player_laps) * _loop_len, HOLD_LEAD)
	if player_laps >= until:
		return 0.0
	return lerpf(_start_lead, HOLD_LEAD, clampf((player_laps - _start_laps) / maxf(until - _start_laps, 0.05), 0.0, 1.0))


## How hard to fight the player right now (0..1): defending a place they are
## about to take, or chasing them down from behind.
func _fight_push() -> float:
	if _loop_len <= 0.0 or not (Modes.mode == "Normal Race" or Modes.mode == "Duel" or Modes.mode == "Elimination"):
		return 0.0
	if _player == null or not is_instance_valid(_player) or _player.race_finished:
		return 0.0
	if _player.progress_idx < 0 or car.progress_idx < 0:
		return 0.0
	var n := float(_pos.size())
	var player_laps := _player.get_race_progress() / n
	var lead := (car.get_race_progress() / n - player_laps) * _loop_len
	var hold := 0.0
	if lead > -HOLD_LOST or Modes.mode == "Duel":     # a lone opponent fights to get back past you
		# The cars give way one by one, each at its own point in the race.
		var fade := clampf((car.ai_hold_laps * Global.AI_HOLD - player_laps) / 0.08, 0.0, 1.0)
		hold = fade * clampf((_planned_lead() + HOLD_RAMP * 0.5 - lead) / HOLD_RAMP, 0.0, 1.0)
	var too_far := -lead - BEHIND_GAP - FIELD_GAP * _between
	return maxf(hold, Global.AI_CHASE * clampf(too_far / CHASE_RAMP, 0.0, 1.0))


## Counts the racers between us and the player, for our place in the queue.
func _count_between(racers: Array) -> void:
	_between = 0
	if _player == null or not is_instance_valid(_player):
		return
	var mine := car.get_race_progress()
	var theirs := _player.get_race_progress()
	for node in racers:
		var o := node as CarController
		if o == null or o == car or o == _player or o.waypoints.size() != car.waypoints.size():
			continue
		var p := o.get_race_progress()
		if p > minf(mine, theirs) and p < maxf(mine, theirs):
			_between += 1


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

	# Waiting behind traffic or braking on purpose is not "stuck".
	var waiting := _follow_cap_ms < 3.0 or _threat_cap_ms < 3.0 or _emergency
	var pinned := car.current_speed < STUCK_SPEED_KMH and _wall_ahead < WALL_STOP_MARGIN
	if (thr > 0.35 and car.current_speed < STUCK_SPEED_KMH and not waiting) or pinned:
		_stuck_time += delta * (1.5 if car.was_wall_blocked else 1.0)
	else:
		_stuck_time = maxf(_stuck_time - delta * 2.0, 0.0)

	if _stuck_time > STUCK_TIME:
		_begin_unstuck()


## Last-resort safety net: a car that makes no race progress for
## NO_PROGRESS_RESET seconds (wedged in a wall pocket, jammed in a pile-up)
## is put back on the racing line at the last waypoint it passed.
func _check_progress(delta: float) -> void:
	if car.race_finished or car.progress_idx < 0:
		_no_progress_time = 0.0
		return
	var p := car.get_race_progress()
	if p > _best_progress + 0.5 or p < _best_progress - 5.0:
		_best_progress = p                    # moved on (or the race was reset)
		_no_progress_time = 0.0
		return
	_no_progress_time += delta
	if _no_progress_time > NO_PROGRESS_RESET:
		_no_progress_time = 0.0
		_reset_to_track()


func _reset_to_track() -> void:
	var n := _pos.size()
	if n < 2:
		return
	var idx := (car.current_wp - 1 + n) % n
	# Step back along the line until the spot is clear of other cars.
	for _i in 4:
		if not _car_near(_pos[idx], 5.0):
			break
		idx = (idx - 1 + n) % n
	var spot := _pos[idx]
	spot.y = maxf(car.global_position.y, spot.y + 0.6)
	car.global_position = spot
	car.look_at(spot + _dir[idx], Vector3.UP)
	car.velocity = Vector3.ZERO
	car.impact_spin = 0.0
	car.shove = Vector3.ZERO
	car.reversing = false
	car.current_gear = 1
	car.current_wp = (idx + 1) % n
	_stuck_time = 0.0
	_unstuck_left = 0.0
	_wall_slide_left = 0.0
	_offset = 0.0
	_side = 0.0
	_braking = false


func _car_near(p: Vector3, radius: float) -> bool:
	for other in car.get_tree().get_nodes_in_group("cars"):
		if other != car and other is Node3D and (other as Node3D).global_position.distance_to(p) < radius:
			return true
	return false


func _begin_unstuck() -> void:
	_stuck_time = 0.0
	_free_time = 0.0
	_braking = false

	_offset = 0.0
	_side = 0.0
	_hold_timer = 0.0

	# Short, straight reverse only (then the car drives round the obstacle).
	_unstuck_left = 0.6

	# Keep steering nearly straight.
	_unstuck_steer = 0.0

func _run_unstuck(delta: float) -> void:
	_unstuck_left -= delta
	_probe_room()          # keep the wall-ahead distance fresh while backing out

	# Check if we're already pointing roughly toward the next waypoint.
	var target_dir := _pos[car.current_wp] - car.global_position
	target_dir.y = 0.0

	if target_dir.length_squared() > 1.0:
		target_dir = target_dir.normalized()

		var forward := -car.transform.basis.z
		forward.y = 0.0
		forward = forward.normalized()

		# If we're not facing backwards anymore, cancel recovery,
		# unless the nose is still right up against a wall (pinned in a corner):
		# then keep backing out until there is room to drive round it.
		if forward.dot(target_dir) > 0.0 and _wall_ahead > WALL_STOP_MARGIN:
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
	return "wp %d | off %.1f side %d | braking %s | corner %.0fm | wall %.0fm | stuck %.1f | skill %.2f agg %.2f" % [
		car.current_wp, _offset, int(_side), str(_braking),
		_corner_dist if _corner_dist != INF else -1.0,
		_wall_ahead if _wall_ahead != INF else -1.0, _stuck_time, skill, aggression
	]
