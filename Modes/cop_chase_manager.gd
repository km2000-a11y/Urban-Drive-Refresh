extends Node

# =========================================================
# COP CHASE — pursuit director
#
# Keeps a pack of cops on the player for the whole chase, growing
# with "heat":
#   - Heat rises over time and every time the player wrecks a cop.
#     Each level allows more cops (HEAT_CAPS) and makes them more
#     aggressive (police_controller.gd `aggression`).
#   - Cops arrive one at a time, mostly from behind and out of view,
#     already moving at the player's speed. From heat 2 some arrive
#     ahead as interceptors/blockers; parked roadblocks
#     go up across the road with a gap to thread.
#   - Cops left far behind are recycled to the player's tail, and if
#     nobody is close for a moment one is sent in straight away.
#   - BUSTED: crawl along with a cop on you for too long and the chase
#     is lost. Escaping means keeping your speed up.
# Tuning lives in the constants below.
# =========================================================

signal chase_failed()
signal chase_completed()
signal time_left_updated(time_left)
signal heat_changed(level)
signal busted()

# Each track is patrolled by its local police car. Anything not listed gets the Caprice.
const DEFAULT_COP := "res://Cars/police_caprice.tscn"
const TRACK_COPS := {
	"Chernobyl": "res://Cars/police_lada_2107.tscn",
	"BogotaAirport": "res://Cars/police_lancer.tscn",
	"AbuDhabi": "res://Cars/police_crown_victoria.tscn",
	"Miami": "res://Cars/police_caprice.tscn",
	"LasVegas": "res://Cars/police_caprice.tscn",
	"NewYork": "res://Cars/police_impala.tscn",
	"Paris": "res://Cars/police_peugeot_406.tscn",
	"Split": "res://Cars/police_octavia.tscn",
	"London": "res://Cars/police_volvo_s60.tscn",
}

# --- Heat ---
const HEAT_CAPS := [3, 4, 5, 6, 6]      # max cops chasing at heat 1..5
const HEAT_SECONDS_PER_LEVEL := 25.0
const HEAT_PER_WRECK := 10.0            # wrecking a cop = 10 s of heat

# --- Pressure ---
const SPAWN_INTERVAL := 2.0             # min seconds between two new cops
const PRESSURE_RADIUS := 60.0           # a cop this close counts as "on your tail"
const PRESSURE_GRACE := 1.5             # seconds of breathing room before help is sent in
const RECYCLE_DISTANCE := 130.0         # cops further back than this get moved to your tail
const RECYCLE_INTERVAL := 2.0

# --- Spawn placement ---
const SPAWN_BEHIND_MIN := 60.0          # metres behind the player, along the road
const SPAWN_BEHIND_MAX := 110.0
const SPAWN_AHEAD_MIN := 120.0
const AHEAD_SPAWN_CHANCE := 0.4        # from heat 2
const NO_SPAWN_FINAL_WPS := 3           # leave the finish stretch alone
const MIN_GAP_TO_OTHER_CARS := 7.0
const DIRECTOR_TICK := 0.25

# --- Roadblocks (parked, from heat 2) ---
const ROADBLOCK_FROM_HEAT := 2
const ROADBLOCK_INTERVAL := 18.0
const ROADBLOCK_AHEAD_MIN := 260.0      # far enough to be out of sight when placed
const ROADBLOCK_HALF_GAP := 4.5         # cars at ±4.5 m: about a 4 m gap in the middle

# --- Busted ---
const BUST_SPEED_KMH := 15.0
const BUST_RADIUS := 6.0               # centre to centre: nose to tail is about 5 m
const BUST_TIME := 6.0                 # seconds held down
const BUST_RECOVER_RATE := 2.0
const BUST_HEAVY_MASS := 1500.0
const BUST_HEAVY_MAX := 1.6
var player_car_path: String = ""
var player_car: CarController = null
var cop_cars: Array[CarController] = []

var chase_active := false
var total_time := 240.0
var time_left := 240.0

var hud: Node = null
var main_scene: Node = null

var heat_time := 0.0
var heat_level := 1
var bust_time := 0.0
var _spawn_cooldown := 0.0
var _recycle_cooldown := 0.0
var _roadblock_cooldown := 0.0
var _no_pressure_time := 0.0
var _tick := 0.0
var _cop_scene: PackedScene = null
var _flank_counter := 0
var _bust_bar: ProgressBar = null
var _bust_label: Label = null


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
	bust_time = 0.0
	_spawn_cooldown = 0.0
	_recycle_cooldown = 0.0
	_roadblock_cooldown = ROADBLOCK_INTERVAL * 0.5
	_no_pressure_time = 0.0
	_tick = 0.0
	_flank_counter = 0
	_bust_bar = null
	_bust_label = null


func spawn_chase(scene: Node) -> void:
	reset()
	await get_tree().process_frame

	main_scene = scene
	var root := scene.get_node(TrackName.track_name)
	_cop_scene = load(TRACK_COPS.get(TrackName.track_name, DEFAULT_COP))   # before the start, so no hitch later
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

	# Opening pack: the heat-1 cops, lined up behind the start.
	for i in range(_max_cops()):
		_spawn_cop(false)

	time_left = total_time
	if hud:
		hud.update_time_left(time_left)
		_build_bust_meter()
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
		_end_chase_failed()
		return

	_add_heat(delta)
	_spawn_cooldown = maxf(_spawn_cooldown - delta, 0.0)
	_recycle_cooldown = maxf(_recycle_cooldown - delta, 0.0)
	_roadblock_cooldown = maxf(_roadblock_cooldown - delta, 0.0)

	_update_bust(delta)
	if not chase_active:
		return

	_tick -= delta
	if _tick <= 0.0:
		_tick = DIRECTOR_TICK
		_direct_pursuit(DIRECTOR_TICK)


func _direct_pursuit(dt: float) -> void:
	_prune_cops()

	var player_fwd := -player_car.global_transform.basis.z
	var nearest := INF
	var farthest: CarController = null   # farthest cop behind (or hopelessly far ahead)
	var farthest_d := 0.0
	var chasing := 0
	for cop in cop_cars:
		if _is_parked(cop):
			continue
		chasing += 1
		var offset := cop.global_position - player_car.global_position
		var d := offset.length()
		nearest = minf(nearest, d)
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

	# 0. Too many (roadblock cops woke up and joined): drop the one furthest back.
	if chasing > _max_cops() + 1 and farthest and farthest_d > 80.0:
		_despawn_cop(farthest)
		return

	# 1. A cop left far behind is useless: put it back on the tail.
	if farthest and farthest_d > RECYCLE_DISTANCE and _recycle_cooldown <= 0.0:
		if _spawn_cop(false):
			_despawn_cop(farthest)
			_recycle_cooldown = RECYCLE_INTERVAL
			_no_pressure_time = 0.0
		return

	# 2. Nobody close for a moment: send someone in right away.
	var pressure_needed := _no_pressure_time >= PRESSURE_GRACE
	if pressure_needed and chasing >= _max_cops() and farthest and farthest_d > PRESSURE_RADIUS * 1.4:
		if _spawn_cop(false):
			_despawn_cop(farthest)
			_no_pressure_time = 0.0
		return

	# 3. Roadblock up ahead every so often at high heat.
	if heat_level >= ROADBLOCK_FROM_HEAT and _roadblock_cooldown <= 0.0:
		if _place_roadblock():
			_roadblock_cooldown = ROADBLOCK_INTERVAL
			return

	# 4. Room for another cop at this heat: add one.
	if chasing < _max_cops() and (_spawn_cooldown <= 0.0 or pressure_needed):
		var ahead := heat_level >= 2 and not pressure_needed and randf() < AHEAD_SPAWN_CHANCE
		if _spawn_cop(ahead) or (ahead and _spawn_cop(false)):
			_spawn_cooldown = SPAWN_INTERVAL
			_no_pressure_time = 0.0


func _prune_cops() -> void:
	var alive: Array[CarController] = []
	for cop in cop_cars:
		if not is_instance_valid(cop) or not cop.is_inside_tree():
			continue
		if cop.get("wrecked"):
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
		# Existing cops get meaner too.
		for cop in cop_cars:
			if is_instance_valid(cop):
				cop.set("aggression", _aggression())
		if hud and hud.has_method("update_heat"):
			hud.update_heat(heat_level)


func _max_cops() -> int:
	return HEAT_CAPS[heat_level - 1]


func _aggression() -> float:
	return 0.45 + 0.125 * (heat_level - 1)     # 0.45 at heat 1 → 0.95 at heat 5


func _near_finish() -> bool:
	# The chase is one lap; progress_steps counts waypoints driven since the start.
	var n := player_car.waypoints.size()
	return n > NO_SPAWN_FINAL_WPS * 2 and player_car.progress_steps >= n - NO_SPAWN_FINAL_WPS


func _is_parked(cop: CarController) -> bool:
	return cop.get("parked") == true


# =========================================================
# BUSTED
# =========================================================

func _update_bust(delta: float) -> void:
	if not is_instance_valid(player_car):
		return

	var speed_kmh: float = Vector3(
		player_car.velocity.x,
		0.0,
		player_car.velocity.z
	).length() * 3.6

	var cop_on_you: bool = false

	for cop in cop_cars:
		if not is_instance_valid(cop):
			continue

		if cop.get("wrecked"):
			continue

		if _is_parked(cop):
			continue

		var distance: float = cop.global_position.distance_to(
			player_car.global_position
		)

		if distance < BUST_RADIUS:
			cop_on_you = true
			break

	# Only accumulate bust when nearly stationary
	# AND an active police car is extremely close.
	if cop_on_you and speed_kmh < BUST_SPEED_KMH:
		bust_time += delta
	else:
		bust_time = maxf(
			bust_time - delta * BUST_RECOVER_RATE,
			0.0
		)

	# Heavy cars take longer to bust.
	var mass_factor: float = clampf(
		player_car.mass / BUST_HEAVY_MASS,
		1.0,
		BUST_HEAVY_MAX
	)

	var bust_limit: float = BUST_TIME * mass_factor

	# Update HUD.
	if is_instance_valid(_bust_bar):
		_bust_bar.value = clampf(
			bust_time / bust_limit,
			0.0,
			1.0
		)

		_bust_bar.visible = bust_time > 0.0

		if is_instance_valid(_bust_label):
			_bust_label.visible = _bust_bar.visible

	# Player busted.
	if bust_time >= bust_limit:
		busted.emit()
		_end_chase_failed()

func _end_chase_failed() -> void:
	chase_active = false
	player_car.controls_enabled = false
	player_car.race_finished = true
	chase_failed.emit()


## Red bar at the top centre of the chase HUD that fills while you're being boxed in.
func _build_bust_meter() -> void:
	var parent := hud.get_node_or_null("Control") as Control
	if parent == null:
		return

	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#E5322D")
	fill.set_corner_radius_all(4)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0, 0, 0, 0.55)
	back.set_corner_radius_all(4)

	_bust_bar = ProgressBar.new()
	_bust_bar.min_value = 0.0
	_bust_bar.max_value = 1.0
	_bust_bar.step = 0.001
	_bust_bar.show_percentage = false
	_bust_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bust_bar.add_theme_stylebox_override("fill", fill)
	_bust_bar.add_theme_stylebox_override("background", back)
	_bust_bar.anchor_left = 0.5
	_bust_bar.anchor_right = 0.5
	_bust_bar.offset_left = -180.0
	_bust_bar.offset_right = 180.0
	_bust_bar.offset_top = 64.0
	_bust_bar.offset_bottom = 80.0
	_bust_bar.visible = false
	parent.add_child(_bust_bar)

	_bust_label = Label.new()
	_bust_label.text = Localization.translate("busted")
	_bust_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bust_label.add_theme_font_size_override("font_size", 26)
	_bust_label.add_theme_color_override("font_color", Color("#E5322D"))
	_bust_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bust_label.anchor_left = 0.5
	_bust_label.anchor_right = 0.5
	_bust_label.offset_left = -180.0
	_bust_label.offset_right = 180.0
	_bust_label.offset_top = 26.0
	_bust_label.offset_bottom = 62.0
	_bust_label.visible = false
	parent.add_child(_bust_label)


# =========================================================
# SPAWNING
# =========================================================

## Spawns one cop behind the player (or ahead, as interceptor/blocker).
## Returns false if no safe, out-of-view spot was found.
func _spawn_cop(ahead: bool) -> bool:
	var spot := _find_spawn_spot(ahead, SPAWN_AHEAD_MIN if ahead else SPAWN_BEHIND_MIN,
		SPAWN_AHEAD_MIN + 120.0 if ahead else SPAWN_BEHIND_MAX, 0.0)
	if spot.is_empty():
		return false

	var cop := _make_cop(_pick_role(ahead), spot.pos, spot.dir)
	# Arrive already moving so a cop behind doesn't start from zero.
	if chase_active and not ahead:
		cop.velocity = (spot.dir as Vector3) * player_car.velocity.length() * 0.95
	return true


## Two cars parked across the road far ahead, leaving a gap in the middle.
func _place_roadblock() -> bool:
	var spot := _find_spawn_spot(true, ROADBLOCK_AHEAD_MIN, ROADBLOCK_AHEAD_MIN + 160.0, ROADBLOCK_HALF_GAP)
	if spot.is_empty():
		return false
	var dir: Vector3 = spot.dir
	var right := dir.cross(Vector3.UP).normalized()
	for side: float in [-1.0, 1.0]:
		var pos: Vector3 = spot.pos + right * (side * ROADBLOCK_HALF_GAP)
		var cop := _make_cop(2, pos, right * side)   # side-on across the lane
		cop.parked = true
	return true


func _make_cop(role: int, pos: Vector3, facing: Vector3) -> PoliceController:
	var cop := _cop_scene.instantiate() as PoliceController
	cop.match_player_direction_on_spawn = false   # we set the heading here
	main_scene.add_child(cop)
	if cop.has_node("Camera3D"):
		cop.get_node("Camera3D").current = false
	cop.add_to_group("cars")
	cop.target_car = player_car
	cop.is_ai = true
	cop.controls_enabled = chase_active
	cop.driver_name = "Police"
	cop.police_role = role
	cop.aggression = _aggression()
	_flank_counter += 1
	cop.set_flank(1.0 if _flank_counter % 2 == 0 else -1.0)

	cop.global_position = pos
	cop.look_at(pos + facing, Vector3.UP)

	# Quicker as heat rises (they also catch up harder when far away).
	cop.top_speed_kmh *= 1.0 + 0.03 * (heat_level - 1)       # +0% → +12% (power fades near the top, so a little goes far)
	cop.zero_to_hundred *= 0.8 - 0.03 * (heat_level - 1)     # 0.80x → 0.68x
	cop.apply_stats()

	if player_car.waypoint_root:
		cop.set_waypoints(player_car.waypoint_root)

	cop_cars.append(cop)
	return cop


func _pick_role(ahead: bool) -> int:
	if ahead:
		return 2 if randf() < 0.5 else 1        # blocker or interceptor
	var r := randf()
	if heat_level >= 2 and r < 0.35:
		return 1                                # interceptor
	return 0                                    # chaser (PIT)


## Walks the waypoint loop from the player (backwards, or forwards for
## ahead spawns) and returns {pos, dir} for the first spot between
## min_d and max_d along the road that is out of view and clear.
## `clear_width` also checks that much room either side (roadblocks).
func _find_spawn_spot(ahead: bool, min_d: float, max_d: float, clear_width: float) -> Dictionary:
	var wps := player_car.waypoints
	var n := wps.size()
	if n < 2:
		return {}

	var step := 1 if ahead else -1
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

		var laterals: Array[float] = [0.0]
		if clear_width <= 0.0:
			laterals.append_array([3.0, -3.0])
		for lateral in laterals:
			var pos := here + right * lateral + Vector3.UP * 0.5
			if not _spot_is_clear(pos, cam):
				continue
			if clear_width > 0.0 and not (_spot_is_clear(pos + right * clear_width, cam) \
					and _spot_is_clear(pos - right * clear_width, cam)):
				continue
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
	if car is PoliceController:
		return
	var color := Cars.selected_color
	if car.has_node("ModelRoot/Body"):
		var body := car.get_node("ModelRoot/Body")
		for child in body.get_children():
			if child is MeshInstance3D:
				var mat: Material = child.get_active_material(0)
				if mat is BaseMaterial3D:
					mat.albedo_color = color
