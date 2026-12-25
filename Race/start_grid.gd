extends RefCounted
## Lays out the race start: the player just past the lap line, the AI cars ahead
## in two staggered lanes along the road.
##
## The tracks' own grid has the cars 8 m apart, so the pack piled into each
## other at the start. Here the player starts just past the LapLine trigger, the
## last AI car is PLAYER_GAP metres ahead along the waypoint path, and every car
## in front of it is another CAR_GAP further on, alternating lanes. Everyone is
## already on lap 1, so the first time a car reaches the line it has finished it.
## Going along the path (rather than straight ahead from the spawn point) keeps
## the grid on the road when it reaches into a bend.

const CAR_GAP := 75.0     # metres along the road between one opponent and the next
const PLAYER_GAP := 130.0  # metres from the player to the nearest opponent
const COP_CHASE_GAP := 18.0   # Cop Chase has no opponents, only the empty slots
const LANE := 3.2         # metres either side of the road's centre line
const LIFT := 0.3         # start a little above the road; the cars settle onto it
const LINE_CLEARANCE := 3.5   # metres between the trigger's front edge and the player's centre

## ai_count: how many AISpawnPoints the mode uses (7 for a full race, 1 for a
## duel, 0 when only the player starts, as in LAN). Unused ones are left alone.
static func arrange(track: Node3D, ai_count: int = 7, car_gap: float = CAR_GAP, player_gap: float = PLAYER_GAP) -> void:
	var spawn := track.get_node_or_null("SpawnPoint") as Node3D
	var wp_root := track.find_child("Waypoints", true, false) as Node3D
	if spawn == null or wp_root == null or wp_root.get_child_count() < 3:
		return
	var ai: Array[Node3D] = []
	for i in range(1, ai_count + 1):
		var p := track.get_node_or_null("AISpawnPoint%d" % i) as Node3D
		if p:
			ai.append(p)

	var pts := PackedVector3Array()
	for wp in wp_root.get_children():
		if wp is Node3D:
			pts.append(wp.global_position)
	var n := pts.size()
	var cum := PackedFloat32Array([0.0])
	for i in n:
		cum.append(cum[i] + _flat(pts[(i + 1) % n] - pts[i]).length())

	var s_player := _project(pts, cum, spawn.global_position)
	var s_start := s_player    # without a lap line the player keeps the track's spot
	# The player is last; the front car starts this far ahead of them.
	var lead := (ai.size() - 1) * car_gap + player_gap if not ai.is_empty() else 0.0
	var line := track.find_child("LapLine", true, false) as Node3D
	if line:
		s_start = _project(pts, cum, line.global_position)
		s_start += _line_half_depth(line, _at(pts, cum, s_start)[1]) + LINE_CLEARANCE
	# Height of the road relative to the path, taken at the player's spawn.
	var road_y: float = _at(pts, cum, s_player)[0].y
	var lift := spawn.global_position.y - road_y + LIFT

	for k in ai.size():
		ai[k].global_transform = _slot(pts, cum, s_start + lead - k * car_gap, LANE if k % 2 == 0 else -LANE, lift)
	# The player takes the next slot, in the other lane from the last AI car.
	spawn.global_transform = _slot(pts, cum, s_start, LANE if ai.size() % 2 == 0 else -LANE, lift)

## Half the lap-line trigger's depth, measured along the road.
static func _line_half_depth(line: Node3D, dir: Vector3) -> float:
	var half := 0.0
	for c in line.get_children():
		if c is CollisionShape3D and c.shape is BoxShape3D:
			var size: Vector3 = (c.shape as BoxShape3D).size
			var b: Basis = c.global_basis
			half = maxf(half, (absf(b.x.dot(dir)) * size.x + absf(b.z.dot(dir)) * size.z) * 0.5)
	return half

static func _slot(pts: PackedVector3Array, cum: PackedFloat32Array, s: float, lane: float, lift: float) -> Transform3D:
	var at := _at(pts, cum, s)
	var pos: Vector3 = at[0]
	var dir: Vector3 = at[1]
	var right := dir.cross(Vector3.UP).normalized()
	pos += right * lane + Vector3.UP * lift
	return Transform3D(Basis.looking_at(dir, Vector3.UP), pos)

## Point on the loop s metres from the first waypoint, and the road direction there.
static func _at(pts: PackedVector3Array, cum: PackedFloat32Array, s: float) -> Array:
	var n := pts.size()
	s = fposmod(s, cum[n])
	var i := 0
	while i < n - 1 and cum[i + 1] < s:
		i += 1
	var a := pts[i]
	var b := pts[(i + 1) % n]
	var seg := maxf(cum[i + 1] - cum[i], 0.001)
	var t := clampf((s - cum[i]) / seg, 0.0, 1.0)
	# Blend the direction with the next segment's near its end, so a car
	# standing on a waypoint isn't skewed by the sharp change of heading.
	var d0 := _flat(b - a).normalized()
	var d1 := _flat(pts[(i + 2) % n] - b).normalized()
	var dir := d0.lerp(d1, smoothstep(0.7, 1.0, t)).normalized()
	return [a.lerp(b, t), dir]

## Distance along the loop of the path point nearest p.
static func _project(pts: PackedVector3Array, cum: PackedFloat32Array, p: Vector3) -> float:
	var n := pts.size()
	var best := INF
	var best_s := 0.0
	for i in n:
		var a := pts[i]
		var ab := _flat(pts[(i + 1) % n] - a)
		var ap := _flat(p - a)
		var t := clampf(ap.dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
		var d := (ap - ab * t).length_squared()
		if d < best:
			best = d
			best_s = cum[i] + ab.length() * t
	return best_s

static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)
