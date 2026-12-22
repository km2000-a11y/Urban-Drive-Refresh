class_name RaceTiming
extends RefCounted
## Accurate finish-time estimates for cars that haven't crossed the line when the race ends.
##
## How it works:
##   * Distances are measured ALONG THE TRACK (the waypoint loop), never as a straight line
##     to the finish line, so looping tracks no longer give nonsense times.
##   * Each car's pace is its own real average along the track since the start
##     (recorded with mark_start() when the countdown ends), so a car that is braking
##     for a corner at the moment the race ends doesn't get a huge time.
##   * order_times() makes sure the leaderboard times never go backwards
##     (a car behind can never show a faster time than the car ahead of it).

const MIN_GAP_MS := 100


static func lap_length(wps: Array) -> float:
	var n := wps.size()
	var l := 0.0
	for i in n:
		l += _flat(wps[i].global_position).distance_to(_flat(wps[(i + 1) % n].global_position))
	return l


## Arc-length position (0..lap length) of point p on the waypoint loop.
## hint = the car's current waypoint, used to avoid snapping onto a nearby
## stretch of road elsewhere on the track; -1 searches the whole loop.
static func path_pos(wps: Array, p: Vector3, hint: int = -1) -> float:
	var n := wps.size()
	if n < 2:
		return 0.0
	var cum := PackedFloat32Array()
	cum.resize(n + 1)
	cum[0] = 0.0
	for i in n:
		cum[i + 1] = cum[i] + _flat(wps[i].global_position).distance_to(_flat(wps[(i + 1) % n].global_position))
	var q := _flat(p)
	var best_d := INF
	var best_s := 0.0
	var idxs: Array = []
	if hint >= 0:
		for k in range(-4, 4):
			idxs.append(posmod(hint + k, n))
	else:
		idxs = range(n)
	for pass_i in 2:
		for i in idxs:
			var a := _flat(wps[i].global_position)
			var b := _flat(wps[(i + 1) % n].global_position)
			var ab := b - a
			var l2 := ab.length_squared()
			var t := 0.0 if l2 < 0.0001 else clampf((q - a).dot(ab) / l2, 0.0, 1.0)
			var d := q.distance_to(a + ab * t)
			if d < best_d:
				best_d = d
				best_s = cum[i] + (cum[i + 1] - cum[i]) * t
		if best_d < 40.0 or hint < 0:
			break
		idxs = range(n)        # hint was off: fall back to a full search
	return best_s


## Distance still to drive (along the track) before this car finishes the race.
static func remaining_distance(car: CarController, lapline: Node3D, laps_done: int, total_laps: int) -> float:
	var wps: Array = car.waypoints
	if wps.size() < 2 or lapline == null:
		return 0.0
	var L := lap_length(wps)
	var s_car := path_pos(wps, car.global_position, car.current_wp)
	var s_line := path_pos(wps, lapline.global_position)
	var to_line := fposmod(s_line - s_car, L)
	var crossings_left := maxi(total_laps - laps_done, 0)
	if crossings_left == 0:
		return 0.0
	return to_line + float(crossings_left - 1) * L


## Call once when the countdown ends, for every car in the race.
static func mark_start(car: CarController, lapline: Node3D, total_laps: int) -> void:
	# -1: the car is behind the line and still has to cross it to begin lap 1.
	car.set_meta("rt_start_remaining", remaining_distance(car, lapline, -1, total_laps))


## Estimated finishing time in ms for a car that hasn't finished yet.
static func estimate_finish_ms(car: CarController, lapline: Node3D, laps_done: int, total_laps: int) -> int:
	var now_ms := car.total_race_time
	if car.finished_time >= 0:
		return car.finished_time
	var remaining := remaining_distance(car, lapline, laps_done, total_laps)
	if remaining <= 0.0:
		return now_ms
	var t := maxf(float(now_ms) / 1000.0, 0.5)
	var pace := 0.0
	if car.has_meta("rt_start_remaining"):
		var covered: float = float(car.get_meta("rt_start_remaining")) - remaining
		if covered > 20.0:
			pace = covered / t
	if pace <= 1.0:
		pace = car.distance_travelled / t           # fallback: odometer average
	if pace <= 1.0:
		pace = maxf(car.current_speed / 3.6, 8.0)
	# Before the start the pace includes the standing start, which the rest of the
	# race won't have: nudge it toward the car's recent speed, but never above it.
	var recent := maxf(car.avg_speed / 3.6, 0.0)
	if recent > pace:
		pace = lerpf(pace, recent, 0.25)
	return now_ms + int(remaining / pace * 1000.0)


## times: Array of ints in finishing order. Makes them non-decreasing.
static func order_times(times: Array) -> Array:
	var out := times.duplicate()
	for i in range(1, out.size()):
		if int(out[i]) < int(out[i - 1]) + MIN_GAP_MS:
			out[i] = int(out[i - 1]) + MIN_GAP_MS
	return out


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)
