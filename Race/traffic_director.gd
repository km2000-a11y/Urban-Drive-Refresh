extends Node

# =========================================================
# TRAFFIC DIRECTOR
#
# Fills the track with commuters (Cars/Traffic/traffic.gd) and keeps them
# where the action is:
#   - The number of cars scales with the track's length
#     (one per METRES_PER_CAR of road, clamped), spread evenly round
#     the loop instead of piling up on random waypoints.
#   - Cars the player has left far behind are quietly moved to the
#     road ahead, out of the camera's view, so there's always traffic
#     to weave through.
# main.gd creates one of these per race (not in LAN or Radar Race).
# =========================================================

const METRES_PER_CAR := 120.0
const MIN_CARS := 10
const MAX_CARS := 20      # recycling keeps the road ahead busy; more cars only cost CPU
const START_CLEAR_RADIUS := 45.0     # keep this far from every grid slot

const RECYCLE_INTERVAL := 0.5
const RECYCLE_BEHIND := 180.0        # further behind the player than this: move it
const RECYCLE_PER_TICK := 2          # cars moved per tick, so it's never all at once
const PLACE_AHEAD_MIN := 140.0       # where recycled cars reappear, along the road
const PLACE_AHEAD_MAX := 380.0
const HIDDEN_BEYOND := 250.0         # in view but further than this counts as hidden
const MIN_GAP := 9.0

var main: Node = null
var wp_root: Node3D = null
var waypoints: Array[Node3D] = []
var cars: Array[CharacterBody3D] = []

var _recycle_timer := 0.0


## Spawns the traffic for this track. `grid` holds the start slots, kept clear.
func setup(main_scene: Node, waypoint_root: Node3D, grid: PackedVector3Array) -> void:
	main = main_scene
	wp_root = waypoint_root
	waypoints.clear()
	for child in wp_root.get_children():
		if child is Node3D:
			waypoints.append(child)
	waypoints.sort_custom(_sort_wp)
	var n := waypoints.size()
	if n < 2:
		return

	var loop_length := 0.0
	for i in range(n):
		loop_length += waypoints[i].global_position.distance_to(waypoints[(i + 1) % n].global_position)

	var count := clampi(int(loop_length / METRES_PER_CAR), MIN_CARS, MAX_CARS)
	var spacing := loop_length / count

	# Walk the loop and drop a car every `spacing` metres (with a little jitter).
	var next_at := randf() * spacing
	var travelled := 0.0
	for i in range(n):
		var a := waypoints[i].global_position
		var b := waypoints[(i + 1) % n].global_position
		var seg_len := a.distance_to(b)
		while next_at <= travelled + seg_len and cars.size() < count:
			var pos := a.lerp(b, (next_at - travelled) / maxf(seg_len, 0.01))
			next_at += spacing * randf_range(0.7, 1.3)
			if _near_grid(pos, grid):
				continue
			_spawn_car(pos)
		travelled += seg_len


func _near_grid(pos: Vector3, grid: PackedVector3Array) -> bool:
	for g in grid:
		if pos.distance_to(g) < START_CLEAR_RADIUS:
			return true
	return false


func _physics_process(delta: float) -> void:
	if cars.is_empty():
		return
	_recycle_timer -= delta
	if _recycle_timer > 0.0:
		return
	_recycle_timer = RECYCLE_INTERVAL

	var player := main.get("player_car") as Node3D
	if not is_instance_valid(player):
		return
	var cam := get_viewport().get_camera_3d()
	var fwd := -player.global_transform.basis.z
	fwd.y = 0.0

	var moved := 0
	for car in cars:
		if moved >= RECYCLE_PER_TICK:
			break
		if not is_instance_valid(car):
			continue
		var offset := car.global_position - player.global_position
		if offset.length() < RECYCLE_BEHIND or offset.dot(fwd) > 0.0:
			continue
		if not _hidden(car.global_position, cam):
			continue
		var spot := _spot_ahead(player, cam)
		if spot == Vector3.INF:
			break                       # nowhere suitable right now; try next tick
		car.call("place_at", spot)
		moved += 1

	# Drop cars that got freed somehow.
	for i in range(cars.size() - 1, -1, -1):
		if not is_instance_valid(cars[i]):
			cars.remove_at(i)


# =========================================================
# SPAWNING / PLACING
# =========================================================

func _spawn_car(pos: Vector3) -> void:
	var path: String = main.call("get_random_traffic_path")
	var scene := load(path) as PackedScene
	if scene == null:
		push_error("Traffic scene missing: " + path)
		return
	var car := scene.instantiate() as CharacterBody3D
	if not car.is_in_group("traffic"):
		car.add_to_group("traffic")
	main.add_child(car)
	car.global_position = _snap_to_ground(pos, car)
	car.call("set_waypoints", wp_root)
	cars.append(car)


## A point on the road ahead of the player that the camera can't see.
func _spot_ahead(player: Node3D, cam: Camera3D) -> Vector3:
	var n := waypoints.size()
	var idx := _nearest_wp(player.global_position)
	var travelled := 0.0
	var candidates: Array[Vector3] = []
	for _i in range(n):
		var next_idx := (idx + 1) % n
		travelled += waypoints[idx].global_position.distance_to(waypoints[next_idx].global_position)
		idx = next_idx
		if travelled < PLACE_AHEAD_MIN:
			continue
		if travelled > PLACE_AHEAD_MAX:
			break
		var pos := waypoints[idx].global_position
		if _hidden(pos, cam) and _clear(pos):
			candidates.append(pos)
	if candidates.is_empty():
		return Vector3.INF
	return _snap_to_ground(candidates.pick_random(), null)


func _hidden(pos: Vector3, cam: Camera3D) -> bool:
	if cam == null:
		return true
	return not cam.is_position_in_frustum(pos) or cam.global_position.distance_to(pos) > HIDDEN_BEYOND


func _clear(pos: Vector3) -> bool:
	for node in get_tree().get_nodes_in_group("traffic"):
		if node is Node3D and (node as Node3D).global_position.distance_to(pos) < MIN_GAP:
			return false
	for node in get_tree().get_nodes_in_group("cars"):
		if node is Node3D and (node as Node3D).global_position.distance_to(pos) < MIN_GAP * 2.0:
			return false
	return true


func _snap_to_ground(pos: Vector3, exclude: CollisionObject3D) -> Vector3:
	var space := main.get_viewport().world_3d.direct_space_state
	var query := PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 2.0, pos + Vector3.DOWN * 3.0)
	if exclude:
		query.exclude = [exclude.get_rid()]
	var hit := space.intersect_ray(query)
	if not hit.is_empty() and (hit["normal"] as Vector3).dot(Vector3.UP) > 0.5:
		return hit["position"] + Vector3.UP * 1.05
	return pos + Vector3.UP * 1.05


func _nearest_wp(pos: Vector3) -> int:
	var best := 0
	var best_d := INF
	for i in range(waypoints.size()):
		var d := pos.distance_squared_to(waypoints[i].global_position)
		if d < best_d:
			best_d = d
			best = i
	return best


static func _sort_wp(a: Node, b: Node) -> bool:
	var na := str(a.name).strip_edges().to_upper().trim_prefix("WP")
	var nb := str(b.name).strip_edges().to_upper().trim_prefix("WP")
	return (int(na) if na.is_valid_int() else 99999) < (int(nb) if nb.is_valid_int() else 99999)
