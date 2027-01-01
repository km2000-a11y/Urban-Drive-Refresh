extends CharacterBody3D

# =========================================================
# TRAFFIC — commuters on their way to work
#
# Each car keeps to a lane (left or right of the centre line, so the
# racing line stays mostly clear), cruises at its own relaxed speed,
# slows for corners and keeps a gap to whatever is in front.
#
# When a racer or cop is about to hit them they PANIC: after a short
# human reaction delay they swerve away from the threat (towards the
# side with room, checked with a ray) and brake, then drift back to
# their lane. Cops coming up from behind make them pull over and slow
# down, like yielding to an emergency vehicle. If something hits
# them they stop, shaken, for a moment before driving on.
# =========================================================

# Kept for compatibility with existing scenes; cruise speed is now per car.
@export var base_speed := 15.0
@export var turn_speed := 3.0
@export var waypoint_reach_distance := 8.0
## Each car of this model gets one of these at random.
@export var paint_colors: PackedColorArray = []

const GRAVITY := 30.0

# --- Commuter behaviour ---
const CRUISE_MIN := 11.0            # m/s (40 km/h)
const CRUISE_MAX := 17.0            # m/s (61 km/h)
const LANE_OFFSET := 3.0            # metres from the centre line
const TRUCK_AHEAD := 70.0           # m: a ramp truck this close in front, or ...
const TRUCK_BEHIND := 25.0          # ... this close behind, gets the lane to itself
const LANE_CHANGE_RATE := 1.4       # m/s sideways when changing lanes calmly
const FOLLOW_GAP_SECONDS := 1.8     # time gap kept to the car ahead
const MIN_GAP := 6.0
const ACCEL := 2.5                  # m/s² — commuters pull away gently
const BRAKE := 7.0                  # m/s²
const PANIC_BRAKE := 14.0

# --- Evasion ---
const THREAT_SCAN_INTERVAL := 0.1
const THREAT_RADIUS := 60.0         # only look at racers/cops this close
const THREAT_MISS_DISTANCE := 3.5   # predicted pass closer than this = danger
const THREAT_HORIZON := 1.6         # seconds ahead we predict
const SWERVE_DISTANCE := 3.2        # metres sideways a panicking driver jerks the wheel
const SWERVE_RATE := 7.0            # m/s sideways while swerving
const MAX_LATERAL := 5.0            # never further than this from the centre line
const SIDE_RAY_LENGTH := 3.5

# --- Being knocked aside (AI racers, and any heavy car) ---
const KNOCK_MIN := 4.0              # m/s sideways (dies away over about a quarter second)
const KNOCK_MAX := 14.0

# --- Police ---
const YIELD_RADIUS := 70.0
const YIELD_LATERAL := 4.8          # pull this far over to let a cop by

# --- Performance ---
# Cars this far from the camera only think every FAR_THINK_EVERY ticks and
# glide along in between; nobody is close enough to notice.
const FAR_DISTANCE := 160.0
const FAR_THINK_EVERY := 3
const WHEEL_RADIUS := 0.12          # near enough for every model; only sets how fast the wheels look

# One list of cars per physics tick, shared by every commuter, instead of
# each of them searching the scene tree several times a tick.
static var _shared_frame := -1
static var _shared_traffic: Array = []
static var _shared_racers: Array = []
static var _shared_trucks: Array = []
static var _shared_focus := Vector3.INF

var cruise_speed := 15.0
var current_speed := 15.0
var current_wp := 0
var waypoints: Array = []

var _lane := LANE_OFFSET            # the lane this commuter wants to be in
var _lateral := LANE_OFFSET         # where they actually are, relative to the centre line
var _reaction_delay := 0.25

var _scan_timer := 0.0
var _panic_time := 0.0              # > 0 while swerving away from a threat
var _panic_lateral := 0.0
var _panic_speed_scale := 1.0
var _pending_threat_time := -1.0    # counts down the reaction delay before panicking
var _pending_side := 0.0
var _pending_ahead := false
var _yield_time := 0.0
var _shaken_time := 0.0
var _blocked_time := 0.0
var _think_phase := 0
var _skipped_delta := 0.0
var _wheels: Array[MeshInstance3D] = []

# One paint material per colour, shared by every commuter wearing it.
static var _paints := {}


func _ready() -> void:
	cruise_speed = randf_range(CRUISE_MIN, CRUISE_MAX)
	current_speed = cruise_speed
	_reaction_delay = randf_range(0.15, 0.4)
	_lane = LANE_OFFSET if randf() < 0.7 else -LANE_OFFSET
	_lateral = _lane
	_think_phase = randi() % FAR_THINK_EVERY
	_dress()


func _dress() -> void:
	for wheel in $Wheels.get_children():
		_wheels.append(wheel as MeshInstance3D)
	if paint_colors.is_empty():
		return
	var colour := paint_colors[randi() % paint_colors.size()]
	if not _paints.has(colour):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = colour
		paint.metallic = 0.12
		paint.metallic_specular = 0.6
		paint.roughness = 0.32
		_paints[colour] = paint
	($Shell as MeshInstance3D).material_override = _paints[colour]


## Rolls the wheels. Their axle is the mesh's own Y axis, pointing outwards on both sides.
func _spin_wheels(delta: float) -> void:
	var angle := fmod(current_speed * delta / WHEEL_RADIUS, TAU)
	for wheel in _wheels:
		wheel.basis *= Basis(Vector3.UP, angle if wheel.position.x < 0.0 else -angle)


static func _refresh_shared(tree: SceneTree, vp: Viewport) -> void:
	var frame := Engine.get_physics_frames()
	if frame == _shared_frame:
		return
	_shared_frame = frame
	_shared_traffic = tree.get_nodes_in_group("traffic")
	_shared_racers = tree.get_nodes_in_group("cars")
	_shared_trucks = tree.get_nodes_in_group("ramps")
	var cam := vp.get_camera_3d()
	_shared_focus = cam.global_position if cam else Vector3.INF


func set_waypoints(root: Node) -> void:
	waypoints.clear()
	for child in root.get_children():
		if child is Node3D:
			waypoints.append(child)
	# Same order the racers use (WP1, WP2, ...), not scene order.
	waypoints.sort_custom(_sort_wp)
	if waypoints.size() < 2:
		return
	place_at(global_position)


## Puts the car on the road at `pos` (projected onto the nearest stretch
## of road), in its lane, facing along the road and already cruising.
## Used at spawn and by traffic_director.gd to move cars ahead of the player.
func place_at(pos: Vector3) -> void:
	var n := waypoints.size()
	if n < 2:
		return

	# Nearest waypoint, then whichever of its two road segments `pos` lies on.
	var best := 0
	var best_d := INF
	for i in range(n):
		var d := pos.distance_squared_to((waypoints[i] as Node3D).global_position)
		if d < best_d:
			best_d = d
			best = i
	var centre := pos
	var best_seg_d := INF
	for end_idx: int in [best, (best + 1) % n]:
		var a := (waypoints[posmod(end_idx - 1, n)] as Node3D).global_position
		var b := (waypoints[end_idx] as Node3D).global_position
		var ab := b - a
		var t := clampf((pos - a).dot(ab) / maxf(ab.length_squared(), 0.01), 0.0, 1.0)
		var on_line := a + ab * t
		var d := Vector2(pos.x - on_line.x, pos.z - on_line.z).length()
		if d < best_seg_d:
			best_seg_d = d
			centre = Vector3(on_line.x, pos.y, on_line.z)
			current_wp = end_idx

	var seg := _segment_dir(current_wp)
	var right := seg.cross(Vector3.UP).normalized()

	# Don't land on top of another commuter: try the other lane, then further on.
	var spot := centre + right * _lane
	for attempt in range(4):
		var candidate := centre + right * _lane + seg * (attempt * 9.0)
		if _spot_free(candidate):
			spot = candidate
			break
		_lane = -_lane
	global_position = spot
	_lateral = _lane
	look_at(global_position + seg, Vector3.UP)

	# Fresh start: cruising, calm.
	current_speed = cruise_speed
	velocity = seg * cruise_speed
	_panic_time = 0.0
	_pending_threat_time = -1.0
	_yield_time = 0.0
	_shaken_time = 0.0
	_blocked_time = 0.0


func _physics_process(delta: float) -> void:
	if waypoints.size() < 2:
		return
	_refresh_shared(get_tree(), get_viewport())

	# Far away: glide on, and only do the full think every few ticks.
	if _shared_focus != Vector3.INF \
			and global_position.distance_squared_to(_shared_focus) > FAR_DISTANCE * FAR_DISTANCE:
		_skipped_delta += delta
		if (Engine.get_physics_frames() + _think_phase) % FAR_THINK_EVERY != 0:
			global_position += Vector3(velocity.x, 0.0, velocity.z) * delta
			return
		delta = _skipped_delta
	_skipped_delta = 0.0

	var forward := _flat(-transform.basis.z)
	var seg := _segment_dir(current_wp)
	var right := seg.cross(Vector3.UP).normalized()
	var wp_pos := (waypoints[current_wp] as Node3D).global_position

	# Advance once we're level with the waypoint (works in any lane).
	if (global_position - wp_pos).dot(seg) > -waypoint_reach_distance * 0.5:
		current_wp = (current_wp + 1) % waypoints.size()
		seg = _segment_dir(current_wp)
		right = seg.cross(Vector3.UP).normalized()
		wp_pos = (waypoints[current_wp] as Node3D).global_position

	# --- Threats, cops, timers ---
	_scan_timer -= delta
	if _scan_timer <= 0.0:
		_scan_timer = THREAT_SCAN_INTERVAL
		_scan_for_threats(forward, right)
		_leave_truck_lane(seg)

	if _pending_threat_time >= 0.0:
		_pending_threat_time -= delta
		if _pending_threat_time < 0.0:
			_start_panic(right)

	_panic_time = maxf(_panic_time - delta, 0.0)
	_yield_time = maxf(_yield_time - delta, 0.0)
	_shaken_time = maxf(_shaken_time - delta, 0.0)

	# --- Where in the road do we want to be? ---
	var want_lateral := _lane
	var lateral_rate := LANE_CHANGE_RATE
	if _panic_time > 0.0:
		want_lateral = _panic_lateral
		lateral_rate = SWERVE_RATE
	elif _yield_time > 0.0:
		want_lateral = YIELD_LATERAL * signf(_lane)
		lateral_rate = LANE_CHANGE_RATE * 2.0
	_lateral = move_toward(_lateral, clampf(want_lateral, -MAX_LATERAL, MAX_LATERAL), lateral_rate * delta)

	# Aim at a point a little way down our lane.
	var lookahead := clampf(current_speed * 0.8, 6.0, 14.0)
	var my_offset := (global_position - wp_pos).dot(right)
	var target := global_position + seg * lookahead + right * (_lateral - my_offset)

	# --- How fast? ---
	var desired_speed := cruise_speed * _corner_factor()
	desired_speed = minf(desired_speed, _follow_speed(forward))
	if _yield_time > 0.0:
		desired_speed = minf(desired_speed, cruise_speed * 0.4)
	if _panic_time > 0.0:
		desired_speed = minf(desired_speed, cruise_speed * _panic_speed_scale)
	if _shaken_time > 0.0:
		desired_speed = 0.0

	var rate := ACCEL if desired_speed > current_speed else (PANIC_BRAKE if _panic_time > 0.0 else BRAKE)
	current_speed = move_toward(current_speed, desired_speed, rate * delta)

	# Stuck behind something for ages (a crashed car): try the other lane.
	if current_speed < 1.0 and _shaken_time <= 0.0:
		_blocked_time += delta
		if _blocked_time > 3.0:
			_lane = -_lane
			_blocked_time = 0.0
	else:
		_blocked_time = 0.0

	# --- Steering (kinematic: turn towards the target, faster when panicking) ---
	var to_target := _flat(target - global_position)
	if to_target != Vector3.ZERO:
		var angle := forward.signed_angle_to(to_target, Vector3.UP)
		var max_turn := (turn_speed * 1.8 if _panic_time > 0.0 else turn_speed * 0.8) * delta
		rotation.y += clampf(angle, -max_turn, max_turn)

	var target_velocity := -transform.basis.z * current_speed
	velocity.x = lerpf(velocity.x, target_velocity.x, delta * 4.0)
	velocity.z = lerpf(velocity.z, target_velocity.z, delta * 4.0)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.01

	move_and_slide()
	_check_hits()
	_spin_wheels(delta)


# =========================================================
# EVASION
# =========================================================

## Looks for racers and cops on a collision course, and cops coming up behind.
func _scan_for_threats(forward: Vector3, right: Vector3) -> void:
	var my_vel := Vector3(velocity.x, 0.0, velocity.z)
	var soonest := INF

	for node in _shared_racers:
		if not is_instance_valid(node) or not (node is CharacterBody3D) or node == self:
			continue
		var car := node as CharacterBody3D
		var rel_pos := car.global_position - global_position
		rel_pos.y = 0.0
		var dist := rel_pos.length()
		if dist > THREAT_RADIUS:
			continue
		var car_vel := Vector3(car.velocity.x, 0.0, car.velocity.z)
		var rel_vel := car_vel - my_vel

		# Cops behind and closing: pull over and let them pass.
		if car is PoliceController and dist < YIELD_RADIUS and rel_pos.dot(forward) < 0.0 \
				and car_vel.length() > 12.0:
			_yield_time = 2.0

		var speed2 := rel_vel.length_squared()
		if speed2 < 16.0:      # closing slower than 4 m/s: not scary
			continue
		var t := clampf(-rel_pos.dot(rel_vel) / speed2, 0.0, THREAT_HORIZON)
		if t <= 0.0 or t >= THREAT_HORIZON:
			continue
		var closest := rel_pos + rel_vel * t
		if closest.length() > THREAT_MISS_DISTANCE or t >= soonest:
			continue

		soonest = t
		# Swerve away from where the threat will pass; dead centre: towards more room.
		var pass_side := closest.dot(right)
		var side := -signf(pass_side) if absf(pass_side) > 0.5 else (-signf(_lateral) if _lateral != 0.0 else 1.0)
		_pending_side = side
		_pending_ahead = rel_pos.dot(forward) > 0.0

	if soonest < INF and _panic_time <= 0.0 and _pending_threat_time < 0.0:
		_pending_threat_time = _reaction_delay


## Ramp trucks (Race/obstacles.gd) are slow and people jump off them: use the other lane near one.
func _leave_truck_lane(seg: Vector3) -> void:
	for truck in _shared_trucks:
		if not is_instance_valid(truck):
			continue
		var ahead: float = (truck.global_position - global_position).dot(seg)
		if ahead < TRUCK_AHEAD and ahead > -TRUCK_BEHIND and truck.get_meta("side") * _lane > 0.0 \
				and truck.global_position.distance_to(global_position) < TRUCK_AHEAD:
			_lane = -_lane
			return


func _start_panic(right: Vector3) -> void:
	var side := _pending_side
	# Wall or another car that way? Swerve the other way; both blocked: just brake.
	if _side_blocked(right * side):
		if not _side_blocked(-right * side):
			side = -side
		else:
			side = 0.0
	_panic_lateral = clampf(_lateral + side * SWERVE_DISTANCE, -MAX_LATERAL, MAX_LATERAL)
	# Something coming at us from the front: stamp on the brakes. From behind: lift and dodge.
	_panic_speed_scale = 0.25 if _pending_ahead else 0.7
	_panic_time = randf_range(1.0, 1.6)


func _side_blocked(dir: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3.UP * 0.6
	var query := PhysicsRayQueryParameters3D.create(from, from + dir.normalized() * SIDE_RAY_LENGTH)
	query.exclude = [get_rid()]
	return not space.intersect_ray(query).is_empty()


## A racer drove into us: get shoved out of its way, then stop, shaken.
## force: 1 = a car of our own weight; heavier ones shove harder.
func knock_aside(from: Vector3, hit_velocity: Vector3, force: float = 1.0) -> void:
	var along := _flat(hit_velocity)
	var right := along.cross(Vector3.UP)
	var side := signf((global_position - from).dot(right))
	if side == 0.0:
		side = 1.0
	if _side_blocked(right * side) and not _side_blocked(-right * side):
		side = -side
	var speed := hit_velocity.length()
	velocity += right * side * clampf(speed * 0.35 * force, KNOCK_MIN, KNOCK_MAX) + along * speed * 0.2
	_shaken_time = randf_range(1.5, 2.5)
	_panic_time = 0.0


## Something hit us: stop, shaken, for a moment.
func _check_hits() -> void:
	for i in range(get_slide_collision_count()):
		var other := get_slide_collision(i).get_collider()
		if other is CharacterBody3D and (other.is_in_group("cars") or other.is_in_group("traffic")):
			var other_speed := Vector3(other.velocity.x, 0.0, other.velocity.z).length()
			if other_speed > 8.0 or current_speed > 8.0:
				_shaken_time = randf_range(1.5, 2.5)
				_panic_time = 0.0
				return


# =========================================================
# CRUISING
# =========================================================

## Slow down for corners: compares this road segment with the next two.
func _corner_factor() -> float:
	var a := _segment_dir(current_wp)
	var b := _segment_dir((current_wp + 1) % waypoints.size())
	var c := _segment_dir((current_wp + 2) % waypoints.size())
	var bend := maxf(a.angle_to(b), a.angle_to(c) * 0.8)
	return lerpf(1.0, 0.5, clampf(bend / 1.2, 0.0, 1.0))


## Speed allowed by whatever is in front of us in our part of the road.
func _follow_speed(forward: Vector3) -> float:
	var allowed := INF
	var look := maxf(current_speed * FOLLOW_GAP_SECONDS * 2.0, 20.0)
	var my_right := forward.cross(Vector3.UP).normalized()

	for list: Array in [_shared_traffic, _shared_racers]:
		for node in list:
			if node == self or not is_instance_valid(node) or not (node is Node3D):
				continue
			var rel: Vector3 = (node as Node3D).global_position - global_position
			rel.y = 0.0
			# In a bend a commuter in the other lane can look dead ahead; two of them
			# used to stop for each other there and block the road.
			if "_lateral" in node and absf(node._lateral - _lateral) > 2.2:
				continue
			var ahead := rel.dot(forward)
			if ahead <= 0.0 or ahead > look or absf(rel.dot(my_right)) > 2.2:
				continue
			var their_speed := 0.0
			if node is CharacterBody3D:
				their_speed = maxf((node as CharacterBody3D).velocity.dot(forward), 0.0)
			var gap := ahead - MIN_GAP
			if gap <= 0.0:
				allowed = 0.0
			else:
				# Ease down to their speed as the gap closes to ~1.8 s.
				var safe := their_speed + gap / FOLLOW_GAP_SECONDS
				allowed = minf(allowed, safe)
	return allowed


func _spot_free(pos: Vector3) -> bool:
	for node in get_tree().get_nodes_in_group("traffic"):
		if node != self and node is Node3D and (node as Node3D).global_position.distance_to(pos) < 7.0:
			return false
	return true


# =========================================================
# HELPERS
# =========================================================

## Direction of the road segment that ends at waypoint `i`.
func _segment_dir(i: int) -> Vector3:
	var n := waypoints.size()
	var a := (waypoints[posmod(i - 1, n)] as Node3D).global_position
	var b := (waypoints[i] as Node3D).global_position
	var d := _flat(b - a)
	return d if d != Vector3.ZERO else _flat(-transform.basis.z)


func _flat(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length_squared() > 0.0001 else Vector3.ZERO


static func _sort_wp(a: Node, b: Node) -> bool:
	var na := str(a.name).strip_edges().to_upper().trim_prefix("WP")
	var nb := str(b.name).strip_edges().to_upper().trim_prefix("WP")
	return (int(na) if na.is_valid_int() else 99999) < (int(nb) if nb.is_valid_int() else 99999)
