extends Node

# =========================================================
# COP CHASE — pursuit director
#
# Instead of pouring 25 cops onto the track, a small pack is kept
# on the player at all times and grows with "heat":
#   - Heat rises over time and every time the player wrecks a cop.
#     Each level allows one more cop on the road (HEAT_CAPS).
#   - Cops arrive one at a time, mostly from behind and out of view,
#     already rolling at the player's speed.
#   - Cops that fall far behind are recycled to the player's tail,
#     and if nobody is close for a few seconds one is sent in, so the
#     pressure never drops off.
# Tuning lives in the constants below.
# =========================================================

signal chase_failed()
signal chase_completed()
signal time_left_updated(time_left)
signal heat_changed(level)

const COP_SCENE := preload("res://Scenes/police_caprice.tscn")

# Max cops on the road at heat 1, 2, 3, 4, 5.
const HEAT_CAPS := [2, 3, 4, 5, 6]
const HEAT_SECONDS_PER_LEVEL := 30.0   # heat goes up one level every 30 s...
const HEAT_PER_WRECK := 12.0           # ...and wrecking a cop adds 12 s of heat

const SPAWN_INTERVAL := 3.5            # min seconds between two new cops
const PRESSURE_RADIUS := 70.0          # a cop this close counts as "on your tail"
const PRESSURE_GRACE := 3.0            # seconds without one before help is sent in
const RECYCLE_DISTANCE := 170.0        # cops further than this get moved back to your tail
const RECYCLE_INTERVAL := 2.0          # at most one recycle every 2 s

const SPAWN_BEHIND_MIN := 45.0         # metres behind the player, along the road
const SPAWN_BEHIND_MAX := 120.0
const SPAWN_AHEAD_MIN := 120.0         # roadblocks/interceptors, from heat 3
const AHEAD_SPAWN_CHANCE := 0.3
const NO_SPAWN_FINAL_WPS := 3          # leave the finish stretch alone
const MIN_GAP_TO_OTHER_CARS := 7.0
const DIRECTOR_TICK := 0.25

var player_car_path: String = ""
var player_car: CarController = null
var cop_cars: Array[CarController] = []

var chase_active := false
var total_time := 180.0
var time_left := 180.0

var hud: Node = null
var main_scene: Node = null

var heat_time := 0.0
var heat_level := 1
var _spawn_cooldown := 0.0
var _recycle_cooldown := 0.0
var _no_pressure_time := 0.0
var _tick := 0.0


# =========================================================
# SETUP
# =========================================================

## Clears everything from the last chase. Safe to call any time
## (the pause menu calls it before restarting).
func reset() -> void:
	chase_active = false
	if is_instance_valid(player_car) and player_car.is_inside_tree():
		player_car.queue_free()
	player_car = null
	for cop in cop_cars:
		if is_instance_valid(cop) and cop.is_inside_tree():
			cop.queue_free()
	cop_cars.clear()
	heat_time = 0.0
	heat_level = 1
	_spawn_cooldown = 0.0
	_recycle_cooldown = 0.0
	_no_pressure_time = 0.0
	_tick = 0.0


func spawn_chase(scene: Node) -> void:
	reset()
	await get_tree().process_frame

	main_scene = scene
	var root := scene.get_node(TrackName.track_name)
	var wp_root := scene.find_child("Waypoints", true, false)

	# PLAYER
	var player_scene := load(player_car_path)
	player_car = player_scene.instantiate() as CarController
	player_car.is_ai = false
	player_car.controls_enabled = false
	player_car.driver_name = "Fugitive"
	player_car.car_name = Cars.selected_car_name
	player_car.global_transform = root.get_node("SpawnPoint").global_transform
	scene.add_child(player_car)
	player_car.apply_stats()
	_apply_player_color(player_car)

	await get_tree().process_frame
	await get_tree().process_frame

	for cam in scene.find_children("*", "Camera3D", true, false):
		cam.current = false
	if player_car.has_node("Camera3D"):
		player_car.get_node("Camera3D").current = true

	if wp_root:
		player_car.set_waypoints(wp_root)

	# Opening pack: just the heat-1 cops, sitting behind the start line.
	for i in range(_max_cops()):
		_spawn_cop(false)

	time_left = total_time
	if hud:
		hud.update_time_left(time_left)
	heat_changed.emit(heat_level)

	RaceResults.clear()
	scene.get_node("Start").start_countdown(get_all_race_cars())


func on_countdown_finished():
	chase_active = true
	if player_car:
		player_car.controls_enabled = true
	for cop in cop_cars:
		if is_instance_valid(cop):
			cop.controls_enabled = true
	MusicManager.play_race_music()


# =========================================================
# PER-FRAME
# =========================================================

func update_chase(delta: float) -> void:
	if not chase_active or not is_instance_valid(player_car):
		return

	time_left -= delta
	if hud:
		hud.update_time_left(time_left)
	time_left_updated.emit(time_left)

	if time_left <= 0.0:
		chase_active = false
		player_car.controls_enabled = false
		player_car.race_finished = true
		chase_failed.emit()
		return

	_add_heat(delta)
	_spawn_cooldown = maxf(_spawn_cooldown - delta, 0.0)
	_recycle_cooldown = maxf(_recycle_cooldown - delta, 0.0)

	_tick -= delta
	if _tick <= 0.0:
		_tick = DIRECTOR_TICK
		_direct_pursuit(DIRECTOR_TICK)


func _direct_pursuit(dt: float) -> void:
	_prune_cops()

	var player_fwd := -player_car.global_transform.basis.z
	var nearest := INF
	var farthest: CarController = null   # farthest cop *behind* (or hopelessly far ahead)
	var farthest_d := 0.0
	for cop in cop_cars:
		var offset := cop.global_position - player_car.global_position
		var d := offset.length()
		nearest = minf(nearest, d)
		# Roadblocks wait up ahead on purpose; only recycle them once they're way off.
		var waiting_ahead := offset.dot(player_fwd) > 0.0 and d < SPAWN_AHEAD_MIN + 180.0
		if not waiting_ahead and d > farthest_d:
			farthest_d = d
			farthest = cop

	if nearest <= PRESSURE_RADIUS:
		_no_pressure_time = 0.0
	else:
		_no_pressure_time += dt

	if _near_finish():
		return

	# 1. A cop that's been left far behind is useless: put it back on the tail.
	if farthest and farthest_d > RECYCLE_DISTANCE and _recycle_cooldown <= 0.0:
		if _spawn_cop(false):
			_despawn_cop(farthest)
			_recycle_cooldown = RECYCLE_INTERVAL
			_no_pressure_time = 0.0
		return

	# 2. Nobody close for a while: send someone in right away.
	var pressure_needed := _no_pressure_time >= PRESSURE_GRACE
	if pressure_needed and cop_cars.size() >= _max_cops() and farthest and farthest_d > PRESSURE_RADIUS * 1.5:
		if _spawn_cop(false):
			_despawn_cop(farthest)
			_no_pressure_time = 0.0
		return

	# 3. Room for another cop at this heat: add one (staggered).
	if cop_cars.size() < _max_cops() and (_spawn_cooldown <= 0.0 or pressure_needed):
		var ahead := heat_level >= 3 and not pressure_needed and randf() < AHEAD_SPAWN_CHANCE
		if _spawn_cop(ahead) or (ahead and _spawn_cop(false)):
			_spawn_cooldown = SPAWN_INTERVAL
			_no_pressure_time = 0.0


func _prune_cops() -> void:
	var alive: Array[CarController] = []
	for cop in cop_cars:
		if not is_instance_valid(cop) or not cop.is_inside_tree():
			continue
		if cop.get("wrecked"):
			# Taken out by the player: it frees itself; raise the heat.
			heat_time += HEAT_PER_WRECK
			continue
		alive.append(cop)
	cop_cars = alive


func _add_heat(seconds: float) -> void:
	heat_time += seconds
	var level := clampi(1 + int(heat_time / HEAT_SECONDS_PER_LEVEL), 1, HEAT_CAPS.size())
	if level != heat_level:
		heat_level = level
		heat_changed.emit(heat_level)
		if hud and hud.has_method("update_heat"):
			hud.update_heat(heat_level)


func _max_cops() -> int:
	return HEAT_CAPS[heat_level - 1]


func _near_finish() -> bool:
	# The chase is one lap; progress_steps counts waypoints driven since the start.
	var n := player_car.waypoints.size()
	return n > NO_SPAWN_FINAL_WPS * 2 and player_car.progress_steps >= n - NO_SPAWN_FINAL_WPS


# =========================================================
# SPAWNING
# =========================================================

## Spawns one cop behind the player (or ahead, for roadblocks).
## Returns false if no safe, out-of-view spot was found.
func _spawn_cop(ahead: bool) -> bool:
	var spot := _find_spawn_spot(ahead)
	if spot.is_empty():
		return false

	var cop := COP_SCENE.instantiate() as PoliceController
	main_scene.add_child(cop)
	if cop.has_node("Camera3D"):
		cop.get_node("Camera3D").current = false
	cop.add_to_group("cars")
	cop.target_car = player_car
	cop.is_ai = true
	cop.controls_enabled = chase_active
	cop.driver_name = "Police"
	cop.car_name = "Brutus Sheriff"
	cop.police_role = _pick_role(ahead)

	var pos: Vector3 = spot.pos
	var dir: Vector3 = spot.dir
	cop.global_position = pos
	cop.look_at(pos + dir, Vector3.UP)

	# Cops get quicker as heat rises (they also rubber-band in police_controller.gd).
	cop.top_speed_kmh *= 1.10 + 0.05 * (heat_level - 1)
	cop.zero_to_hundred *= 0.75 - 0.04 * (heat_level - 1)
	cop.apply_stats()

	if player_car.waypoint_root:
		cop.set_waypoints(player_car.waypoint_root)

	# Arrive already rolling so a cop behind doesn't start from zero.
	if chase_active and not ahead:
		cop.velocity = dir * player_car.velocity.length() * 0.9

	cop_cars.append(cop)
	return true


func _pick_role(ahead: bool) -> int:
	if ahead:
		return 2 if randf() < 0.6 else 1        # roadblock or interceptor
	if heat_level >= 2 and randf() < 0.3:
		return 1                                # interceptor
	return 0                                    # chaser


## Walks the waypoint loop from the player (backwards, or forwards for
## ahead spawns) and returns {pos, dir} for the first spot that is far
## enough, out of the camera's view and clear of other cars.
func _find_spawn_spot(ahead: bool) -> Dictionary:
	var wps := player_car.waypoints
	var n := wps.size()
	if n < 2:
		return {}

	var step := 1 if ahead else -1
	var min_d := SPAWN_AHEAD_MIN if ahead else SPAWN_BEHIND_MIN
	var max_d := min_d + 120.0 if ahead else SPAWN_BEHIND_MAX
	var cam := get_viewport().get_camera_3d()

	var idx := _player_wp()
	var travelled := 0.0
	for _i in range(n):
		var next_idx := posmod(idx + step, n)
		travelled += (wps[idx] as Node3D).global_position.distance_to((wps[next_idx] as Node3D).global_position)
		idx = next_idx
		if travelled < min_d:
			continue
		if travelled > max_d:
			break

		# Driving direction at this waypoint is towards the next one in race order.
		var here := (wps[idx] as Node3D).global_position
		var dir := (wps[posmod(idx + 1, n)] as Node3D).global_position - here
		dir.y = 0.0
		if dir.length_squared() < 0.01:
			continue
		dir = dir.normalized()
		var right := dir.cross(Vector3.UP).normalized()

		for lateral: float in [0.0, 3.0, -3.0]:
			var pos := here + right * lateral + Vector3.UP * 0.5
			if _spot_is_clear(pos, cam):
				return {"pos": pos, "dir": dir}
	return {}


func _spot_is_clear(pos: Vector3, cam: Camera3D) -> bool:
	# Never pop into view.
	if cam and cam.is_position_in_frustum(pos) and cam.global_position.distance_to(pos) < 250.0:
		return false
	if pos.distance_to(player_car.global_position) < MIN_GAP_TO_OTHER_CARS * 3.0:
		return false
	for cop in cop_cars:
		if is_instance_valid(cop) and cop.global_position.distance_to(pos) < MIN_GAP_TO_OTHER_CARS:
			return false
	return true


func _despawn_cop(cop: CarController) -> void:
	cop_cars.erase(cop)
	if is_instance_valid(cop):
		cop.queue_free()


## The player's position on the (sorted) waypoint loop.
func _player_wp() -> int:
	if player_car.progress_idx >= 0:
		return player_car.progress_idx
	var best := 0
	var best_d := INF
	for i in range(player_car.waypoints.size()):
		var d := player_car.global_position.distance_squared_to((player_car.waypoints[i] as Node3D).global_position)
		if d < best_d:
			best_d = d
			best = i
	return best


# =========================================================
# END OF CHASE
# =========================================================

func player_completed_lap():
	if not chase_active:
		return
	chase_active = false
	if player_car:
		player_car.controls_enabled = false
		player_car.race_finished = true
	chase_completed.emit()


func get_all_race_cars() -> Array:
	var arr := []
	if player_car:
		arr.append(player_car)
	for cop in cop_cars:
		arr.append(cop)
	return arr


func _apply_player_color(car: CarController) -> void:
	if car.car_name == "Brutus Sheriff":
		return
	var color := Cars.selected_color
	if car.has_node("ModelRoot/Body"):
		var body := car.get_node("ModelRoot/Body")
		for child in body.get_children():
			if child is MeshInstance3D:
				var mat: Material = child.get_active_material(0)
				if mat is BaseMaterial3D:
					mat.albedo_color = color
