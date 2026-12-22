extends RefCounted
## Lays out the race start: the AI cars in two staggered lanes along the road,
## the player behind them.
##
## The tracks' own grid has the cars 8 m apart, so the pack piled into each
## other at the start. The front car stays where the track puts it (just
## before the start line); every car after it is CAR_GAP metres further back
## along the waypoint path, alternating lanes, and the player starts CAR_GAP
## behind the last one. Going along the path (rather than straight back from
## the spawn point) keeps the grid on the road if it reaches back into a bend.

const CAR_GAP := 18.0     # metres along the road between one car and the next
const LANE := 3.2         # metres either side of the road's centre line
const LIFT := 0.3         # start a little above the road; the cars settle onto it

static func arrange(track: Node3D) -> void:
	var spawn := track.get_node_or_null("SpawnPoint") as Node3D
	var wp_root := track.find_child("Waypoints", true, false) as Node3D
	if spawn == null or wp_root == null or wp_root.get_child_count() < 3:
		return
	var ai: Array[Node3D] = []
	for i in range(1, 8):
		var p := track.get_node_or_null("AISpawnPoint%d" % i) as Node3D
		if p:
			ai.append(p)
	if ai.is_empty():
		return

	var pts := PackedVector3Array()
	for wp in wp_root.get_children():
		if wp is Node3D:
			pts.append(wp.global_position)
	var n := pts.size()
	var cum := PackedFloat32Array([0.0])
	for i in n:
		cum.append(cum[i] + _flat(pts[(i + 1) % n] - pts[i]).length())
	var loop_len := cum[n]

	# Front of the grid: the AI slot furthest down the road from the player.
	var s_player := _project(pts, cum, spawn.global_position)
	var front := 0.0
	for p in ai:
		var ahead := fposmod(_project(pts, cum, p.global_position) - s_player, loop_len)
		if ahead < loop_len * 0.5:
			front = maxf(front, ahead)
	front += s_player
	# Height of the road relative to the path, taken at the player's spawn.
	var road_y: float = _at(pts, cum, s_player)[0].y
	var lift := spawn.global_position.y - road_y + LIFT

	for k in ai.size():
		ai[k].global_transform = _slot(pts, cum, front - k * CAR_GAP, LANE if k % 2 == 0 else -LANE, lift)
	var player_lane := -LANE if ai.size() % 2 == 0 else LANE
	spawn.global_transform = _slot(pts, cum, front - ai.size() * CAR_GAP, -player_lane, lift)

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
