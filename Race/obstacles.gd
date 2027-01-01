extends Node3D
## Ramp trucks to jump from and roadside props to smash, laid out per track.
##
## The layout is worked out from the track's waypoints when a race starts, always the
## same way, so LAN players see the same things in the same places.
##   Ramp trucks: drive round the track with the race, spread out along it, each keeping
##     to its own side of the road. base_car.gd does the jumping. In LAN the host says
##     where they are.
##   Props: along the edges of the road, outside the lanes traffic and racers use.
##     They have no physics body: this script notices a car reaching one, takes a
##     little of its speed and lets the prop fly apart.

const Models := preload("res://Race/prop_models.gd")
const StartGrid := preload("res://Race/start_grid.gd")

## What stands where. "turn_signs" marks the bends; "groups" are used in turn and "extras"
## stand in the gaps between them, further apart.
const LAYOUT := {
	"BogotaAirport": {"groups": ["barriers"], "extras": ["gate"], "turn_signs": true, "truck": Color(0.86, 0.87, 0.88)},
	"Chernobyl": {"groups": ["barricades", "crates"], "extras": ["no_entry"], "truck": Color(0.30, 0.36, 0.24)},
	"AbuDhabi": {"groups": ["stop_sign", "crates"], "truck": Color(0.93, 0.91, 0.84)},
	"Split": {"groups": ["cafe", "stalls", "cafe"], "accent": ["2f6fb5", "c8332b"], "truck": Color(0.15, 0.36, 0.66)},
	"NewYork": {"groups": ["crates", "stalls"], "accent": ["c8332b", "e0a416"], "truck": Color(0.88, 0.62, 0.08)},
	"LasVegas": {"groups": [], "truck": Color(0.45, 0.08, 0.50)},
	"Miami": {"groups": ["beach"], "turn_signs": true, "accent": ["1fa3a8", "ee5a8c", "f0a020"], "truck": Color(0.10, 0.62, 0.64)},
	"Paris": {"groups": [], "truck": Color(0.14, 0.20, 0.42)},
	"USASpeedway": {"groups": ["tyres", "pit", "tyres"], "truck": Color(0.74, 0.08, 0.08)},
	"London": {"groups": ["stalls", "crates"], "accent": ["1e6b3a", "b3212c"], "truck": Color(0.10, 0.28, 0.20)},
}

## Kind: [share of speed a 1400 kg car keeps, sound]
const PROPS := {
	"barrier": [0.94, "plastic"], "barricade": [0.95, "wood"], "crate": [0.95, "wood"],
	"chair": [0.985, "wood"], "table": [0.97, "wood"], "stall": [0.90, "wood"],
	"stop_sign": [0.97, "metal"], "turn_left": [0.96, "metal"], "turn_right": [0.96, "metal"],
	"beach_chair": [0.98, "wood"], "parasol": [0.98, "wood"],
	"tyres": [0.96, "plastic"], "pit_stand": [0.90, "metal"],
	"gate_left": [0.95, "metal"], "gate_right": [0.95, "metal"], "no_entry": [0.96, "metal"],
}
const SOUNDS := {
	"wood": preload("res://Audio/SFX/smash_wood.wav"),
	"metal": preload("res://Audio/SFX/smash_metal.wav"),
	"plastic": preload("res://Audio/SFX/smash_plastic.wav"),
}

const STEP := 10.0                   # m between the spots looked at along the road
const GROUP_GAP := 85.0              # m between one group of props and the next
const EXTRA_GAP := 170.0             # m between extras
const INNER_EDGE := 4.4              # m from the centre line: nothing stands closer
const START_CLEAR := 20.0            # m either side of where the player starts
const SIGN_TURN := 0.35              # rad of bend within SIGN_LOOK that deserves signs
const SIGN_LOOK := 45.0
const SEEN_FROM := 230.0             # m: props further away aren't drawn

const TRUCK_SPEED := 10.0            # m/s (36 km/h) ...
const TRUCK_BEND_SPEED := 6.5        # ... and in a tight bend
const TRUCK_PULL := 3.0              # m/s2
const TRUCK_BRAKE := 9.0
const TRUCK_LANE := 2.7              # m from the centre line: clear of the props, with room to pass
const TRUCK_LOOK := 24.0             # m in front of its nose it watches for cars
const TRUCK_GAP := 3.0               # m it stops short of one
const TRUCK_FIRST := 165.0           # m from the lap line to the first truck at the start
const TRUCK_GRID_GAP := 12.0         # m it keeps from a car's place on the start grid
const RAMP_EVERY := 850.0            # m of track per truck
const RAMP_MIN := 2
const RAMP_MAX := 5
const LAP_LINE_HEIGHT := 12.0        # m: a car flying off a truck still crosses it
const LAN_EVERY := 14                # ticks between the host's reports

const CELL := 8.0                    # m, size of the squares props are looked up by
const HIT_SPEED := 1.5               # m/s: slower than this nothing breaks
const PIECES_MAX := 80               # flying at once; the oldest goes first
const PIECE_LIFE := 5.0
const GRAVITY := 22.0

var ramps: Array[StaticBody3D] = []
var _trucks: Array[Truck] = []       # the same trucks, in the same order
var _rolling := false                # they set off when the race does
var _lan := false
var props: Array[Dictionary] = []    # {node, kind, at, reach, height, on, arm}; on = index it stands on, -1 = the road;
                                     # arm = how far a parking barrier reaches over the road, from `at`

var _cells := {}                     # Vector2i -> indices of props near that square
var _bodies := {}                    # car's instance id -> [half width, half length, middle z, bottom y]
var _pieces: Array[Dictionary] = []
var _players: Array[AudioStreamPlayer] = []
var _next_player := 0

var _pts := PackedVector3Array()
var _cum := PackedFloat32Array()
var _ground := 0.0


class Truck:
	var body: StaticBody3D
	var path: PackedVector3Array     # the centre line moved over to its lane, one point per waypoint
	var side := 1.0                  # 1 = right of the centre line
	var s := 0.0                     # m along the centre line to its back end
	var speed := 0.0
	var behind := 0.0                # LAN: m still to make up on what the host said
	var axles: Array[MeshInstance3D] = []
	var decoys: Array[CharacterBody3D] = []


## Call once the track is in the tree and its collision is ready.
func setup(track: Node3D, track_name: String, with_ramps: bool, lan := false) -> void:
	_lan = lan
	process_physics_priority = 10        # after the cars have moved
	var wp_root := track.find_child("Waypoints", true, false)
	if wp_root == null or not LAYOUT.has(track_name):
		return
	for wp in wp_root.get_children():
		if wp is Node3D:
			_pts.append((wp as Node3D).global_position)
	if _pts.size() < 3:
		return
	_cum.append(0.0)
	for i in _pts.size():
		_cum.append(_cum[i] + _pts[i].distance_to(_pts[(i + 1) % _pts.size()]))
	_ground = _pts[0].y
	for i in 3:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)

	var layout: Dictionary = LAYOUT[track_name]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(track_name)
	var taken: Array[Vector3] = []       # [from, to, side] stretches of edge already in use
	var line := track.find_child("LapLine", true, false) as Node3D
	var line_s := _along(line.global_position) if line else 0.0
	if with_ramps:
		_place_trucks(track, layout["truck"], line_s)
		_raise_lap_line(line)
	var spawn := track.get_node_or_null("SpawnPoint") as Node3D
	if spawn:
		var s := _along(spawn.global_position)
		for side: float in [-1.0, 1.0]:
			taken.append(Vector3(s - START_CLEAR, s + START_CLEAR, side))
	if layout.get("turn_signs", false):
		_place_turn_signs(taken)
	_place_groups(layout["groups"], GROUP_GAP, layout, rng, taken)
	_place_groups(layout.get("extras", []), EXTRA_GAP, layout, rng, taken)


# =========================================================
# LAYOUT
# =========================================================

func _length() -> float:
	return _cum[_cum.size() - 1]


func _along(p: Vector3) -> float:
	return StartGrid._project(_pts, _cum, p)


## Distance from s to t going forward round the loop.
func _ahead(s: float, t: float) -> float:
	return fposmod(t - s, _length())


## Transform on the road: -Z along it, X to the right, at the centre line.
func _spot(s: float) -> Transform3D:
	s = fposmod(s, _length())
	var n := _pts.size()
	var i := clampi(_cum.bsearch(s, false) - 1, 0, n - 1)
	var a := _pts[i]
	var b := _pts[(i + 1) % n]
	return Transform3D(Basis.looking_at(b - a, Vector3.UP), a.move_toward(b, s - _cum[i]))


## Metres from the centre line to the wall on that side, INF if there is none close by.
func _edge(spot: Transform3D, side: float) -> float:
	var from := spot.origin + Vector3.UP * 0.5
	var query := PhysicsRayQueryParameters3D.create(from, from + spot.basis.x * side * 16.0)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return from.distance_to(hit["position"]) if not hit.is_empty() else INF


func _free(s: float, before: float, after: float, side: float, taken: Array[Vector3]) -> bool:
	for t in taken:
		if t.z != side:
			continue
		var gap := _ahead(s - before, t.x)
		if gap < before + after or _ahead(t.x, s - before) < t.y - t.x:
			return false
	return true


func _place_trucks(track: Node3D, paint: Color, line_s: float) -> void:
	var total := _length()
	var count := clampi(roundi(total / RAMP_EVERY), RAMP_MIN, RAMP_MAX)
	var grid := PackedFloat32Array()
	for spot in track.get_children():
		if spot is Node3D and "SpawnPoint" in spot.name:
			grid.append(_along((spot as Node3D).global_position))
	var mesh := Models.truck(paint)
	var axle := Models.truck_axle()
	var shape := Models.truck_shape()
	var lanes := {1.0: _lane_path(TRUCK_LANE), -1.0: _lane_path(-TRUCK_LANE)}
	for i in count:
		var truck := Truck.new()
		truck.side = 1.0 if i % 2 == 0 else -1.0
		truck.path = lanes[truck.side]
		truck.s = line_s + TRUCK_FIRST + i * total / count
		for attempt in 20:
			var clear := true
			for g in grid:
				clear = clear and _ahead(truck.s - TRUCK_GRID_GAP, g) > Models.RAMP_LENGTH + TRUCK_GRID_GAP * 2.0
			if clear:
				break
			truck.s += 5.0
		var body := StaticBody3D.new()
		body.name = "RampTruck%d" % (i + 1)
		body.set_meta("side", truck.side)
		body.add_to_group("ramps")
		var look := MeshInstance3D.new()
		look.mesh = mesh
		look.material_override = Models.material()
		body.add_child(look)
		for z: float in Models.TRUCK_AXLES:
			var wheels := MeshInstance3D.new()
			wheels.mesh = axle
			wheels.material_override = Models.material()
			wheels.position = Vector3(0.0, Models.TRUCK_WHEEL, z)
			body.add_child(wheels)
			truck.axles.append(wheels)
		var solid := CollisionShape3D.new()
		solid.shape = shape
		body.add_child(solid)
		# Commuters and AI racers steer round the cars in the "traffic" group. Two bodies
		# without a shape stand in for the truck there, one for each half of its length.
		for z: float in [-0.22, -0.78]:
			var decoy := CharacterBody3D.new()
			decoy.position = Vector3(0.0, 0.4, z * Models.RAMP_LENGTH)
			decoy.add_to_group("traffic")
			body.add_child(decoy)
			truck.decoys.append(decoy)
		truck.body = body
		add_child(body)
		ramps.append(body)
		_trucks.append(truck)
		_put(truck)


## The centre line moved `lat` metres to the right, mitred so it has no jumps at the waypoints,
## and swung wide in the bends: a truck is long, and would cut across the inside of them.
func _lane_path(lat: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	var n := _pts.size()
	for i in n:
		var before := (_pts[i] - _pts[(i - 1 + n) % n]).cross(Vector3.UP).normalized()
		var after := (_pts[(i + 1) % n] - _pts[i]).cross(Vector3.UP).normalized()
		var right := (before + after).normalized()
		# On the inside of a hairpin it keeps to the middle of the road.
		var bend := (-_spot(_cum[i] - 10.0).basis.z).signed_angle_to(-_spot(_cum[i] + 10.0).basis.z, Vector3.UP)
		var inside := maxf(-bend * signf(lat) - 0.5, 0.0)       # + bend = left
		var keep := maxf(absf(lat) - inside * 4.0, -0.5) * signf(lat)
		out.append(_pts[i] + right * keep / maxf(right.dot(after), 0.5))
	var lane := out.duplicate()
	var half := Models.RAMP_LENGTH * 0.5
	for again in 4:
		var moved := out.duplicate()
		for i in n:
			var middle := (_lane_point(out, _cum[i] - half) + _lane_point(out, _cum[i] + half)) * 0.5
			moved[i] += (lane[i] - middle) * 0.8
		out = moved
	return out


## A point on a lane path, its corners rounded off.
func _lane_point(path: PackedVector3Array, s: float) -> Vector3:
	var sum := Vector3.ZERO
	for k: float in [-4.0, -2.0, 0.0, 2.0, 4.0]:
		var at := fposmod(s + k, _length())
		var i := clampi(_cum.bsearch(at, false) - 1, 0, path.size() - 1)
		sum += path[i].lerp(path[(i + 1) % path.size()], (at - _cum[i]) / maxf(_cum[i + 1] - _cum[i], 0.01))
	return sum / 5.0


func _put(truck: Truck) -> void:
	var back := _lane_point(truck.path, truck.s)
	var nose := _lane_point(truck.path, truck.s + Models.RAMP_LENGTH)
	truck.body.global_transform = Transform3D(Basis.looking_at(nose - back, Vector3.UP), back)


## Trucks can be anywhere, also just before the line.
func _raise_lap_line(line: Node3D) -> void:
	if line == null:
		return
	for child in line.get_children():
		var cs := child as CollisionShape3D
		if cs and cs.shape is BoxShape3D:
			var box := cs.shape.duplicate() as BoxShape3D
			cs.position.y += maxf(LAP_LINE_HEIGHT - box.size.y, 0.0) * 0.5
			box.size.y = maxf(box.size.y, LAP_LINE_HEIGHT)
			cs.shape = box


func _place_turn_signs(taken: Array[Vector3]) -> void:
	var s := 0.0
	var rest := 0.0
	while s < _length():
		var here := -_spot(s).basis.z
		var there := -_spot(s + SIGN_LOOK).basis.z
		var bend := here.signed_angle_to(there, Vector3.UP)       # + = left
		if absf(bend) > SIGN_TURN and rest <= 0.0:
			# On the outside of the bend, where you'd end up if you missed it.
			var side := signf(bend)
			var put := 0
			for k in 3:
				var at := s + SIGN_LOOK * 0.35 + k * 8.0
				if _free(at, 3.0, 3.0, side, taken):
					put += 1
					_add(("turn_left" if bend > 0.0 else "turn_right"), at, side, 0.55, 0.0)
			if put > 0:
				taken.append(Vector3(s, s + SIGN_LOOK, side))
				rest = 70.0
		s += STEP
		rest -= STEP


func _place_groups(groups: Array, gap: float, layout: Dictionary, rng: RandomNumberGenerator, taken: Array[Vector3]) -> void:
	if groups.is_empty():
		return
	var accents: Array = layout.get("accent", ["c8332b"])
	var count := int(_length() / gap)
	for i in count:
		var s := (i + rng.randf_range(0.2, 0.8)) * _length() / count
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		if not _free(s, 8.0, 8.0, side, taken):
			side = -side
			if not _free(s, 8.0, 8.0, side, taken):
				continue
		taken.append(Vector3(s - 2.0, s + 8.0, side))
		var color: String = accents[i % accents.size()]
		var other: String = accents[(i + 1) % accents.size()]
		match groups[i % groups.size()]:
			"barriers":
				for k in 4:
					_add("barrier", s + k * 1.05, side, 0.9 + (k % 2) * 0.12, PI * 0.5 + rng.randf_range(-0.12, 0.12))
			"barricades":
				for k in 3:
					_add("barricade", s + k * 2.2, side, 0.9 + k * 0.35, rng.randf_range(-0.2, 0.2))
			"crates":
				var base := []
				for k in 4:
					base.append(_add("crate", s + (k / 2) * 0.5, side, 0.45 + (k % 2) * 0.5, rng.randf_range(-0.1, 0.1)))
				for k in 2:
					_add("crate", s + k * 0.5, side, 0.7, rng.randf_range(-0.3, 0.3), base[k * 2])
				_add("crate", s + 2.0, side, 0.8 + rng.randf() * 0.5, rng.randf() * PI)
			"stop_sign":
				_add("stop_sign", s, side, 0.5, 0.0)
				_add("stop_sign", s + 14.0, side, 0.5, 0.0)
			"cafe":
				for k in 2:
					_add("table:" + color, s + k * 2.1, side, 1.15, 0.0)
					for c in 3:
						var a := c * TAU / 3.0 + k
						_add("chair:" + other, s + k * 2.1 + cos(a) * 0.48, side, 1.15 + sin(a) * 0.48, -a - PI * 0.5 * side)
			"stalls":
				for k in 2:
					_add("stall:" + (color if k == 0 else other), s + k * 1.6, side, 0.75, -side * PI * 0.5)
				_add("crate", s + 2.9, side, 0.6, rng.randf() * PI)
			"gate":
				_add("gate_left" if side > 0.0 else "gate_right", s, side, 0.35, 0.0)
			"no_entry":
				_add("no_entry", s, side, 0.9, 0.0)
			"beach":
				for k in 4:
					_add("beach_chair:" + (color if k % 2 == 0 else other), s + k * 0.85, side, 1.0, -side * PI * 0.5 + rng.randf_range(-0.15, 0.15))
				_add("parasol:" + other, s + 0.42, side, 0.75, 0.0)
				_add("parasol:" + color, s + 2.1, side, 0.75, 0.0)
			"tyres":
				for k in 6:
					_add("tyres", s + k * 0.42, side, 0.5 + (k % 2) * 0.1, rng.randf() * PI)
			"pit":
				_add("pit_stand", s, side, 1.1, -side * PI * 0.5)
				for k in 3:
					_add("tyres", s + 1.2 + k * 0.42, side, 0.7, rng.randf() * PI)


## Puts one prop `out` metres in from the wall, turned by `turn` from facing oncoming cars.
## Returns its index, or -1 if there is no room for it there.
func _add(kind: String, s: float, side: float, out: float, turn: float, on := -1) -> int:
	var spot := _spot(s)
	var edge := _edge(spot, side)
	var model := Models.model(kind)
	if edge == INF:
		return -1
	var across := edge - maxf(out, minf(model["reach"], 0.6) + 0.05)
	var arm := Vector3.ZERO
	var reach := minf(model["reach"], 0.6)
	if kind.begins_with("gate_"):
		across = edge - out
		reach = 0.25
		arm = spot.basis.x * -side * Models.GATE_ARM * Models.SIZE
	if across - arm.length() - reach < INNER_EDGE - (0.5 if arm == Vector3.ZERO else 0.75):
		return -1
	var node := MeshInstance3D.new()
	node.mesh = model["whole"]
	node.material_override = Models.material()
	node.visibility_range_end = SEEN_FROM
	add_child(node)
	var up := 0.0
	if on >= 0:
		up = props[on]["height"]
	var at := spot.origin + spot.basis.x * side * across
	at.y = _ground + up
	node.global_transform = Transform3D(spot.basis * Basis(Vector3.UP, turn), at)
	props.append({"node": node, "kind": kind, "at": at, "reach": reach, "height": model["height"] + up, "on": on, "arm": arm})
	var index := props.size() - 1
	# A car looks only in the square it is in, so list the prop in every square in reach of it.
	var cell := _cell(at)
	for x in range(-1, 2):
		for z in range(-1, 2):
			_cells.get_or_add(cell + Vector2i(x, z), []).append(index)
	return index


func _cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / CELL), floori(p.z / CELL))


# =========================================================
# TRUCKS
# =========================================================

func _drive_trucks(delta: float) -> void:
	if not _rolling:
		_rolling = get_parent().get("race_started") == true
		return
	var others := get_tree().get_nodes_in_group("cars") + get_tree().get_nodes_in_group("traffic")
	for truck in _trucks:
		var ahead := _lane_point(truck.path, truck.s + 32.0) - _lane_point(truck.path, truck.s + 25.0)
		var bend := (-truck.body.global_basis.z).angle_to(ahead)
		var wanted := lerpf(TRUCK_SPEED, TRUCK_BEND_SPEED, clampf(bend / 0.8, 0.0, 1.0))
		wanted = minf(wanted, _clear_speed(truck, others))
		truck.speed = move_toward(truck.speed, wanted, (TRUCK_PULL if wanted > truck.speed else TRUCK_BRAKE) * delta)
		var catch_up := clampf(truck.behind, -4.0 * delta, 4.0 * delta)
		truck.behind -= catch_up
		truck.s = fposmod(truck.s + truck.speed * delta + catch_up, _length())
		_put(truck)
		var velocity := -truck.body.global_basis.z * truck.speed
		for decoy in truck.decoys:
			decoy.velocity = velocity
		for axle in truck.axles:
			axle.rotate_x(-truck.speed * delta / Models.TRUCK_WHEEL)
	if _lan and Engine.get_physics_frames() % LAN_EVERY == 0 and multiplayer.has_multiplayer_peer() \
			and multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED \
			and multiplayer.is_server():
		var report := PackedFloat32Array()
		for truck in _trucks:
			report.append_array([truck.s, truck.speed])
		_trucks_at.rpc(report)


## How fast it may go without running into whatever is in front of it.
func _clear_speed(truck: Truck, others: Array) -> float:
	var allowed := INF
	var at := truck.body.global_transform
	for other in others:
		if not other is CharacterBody3D or other in truck.decoys:
			continue
		var car := other as CharacterBody3D
		var p := (car.global_position - at.origin) * at.basis
		var gap := -p.z - Models.RAMP_LENGTH
		if gap < -1.0 or gap > TRUCK_LOOK or absf(p.x) > Models.RAMP_WIDTH * 0.5 + 0.6 or p.y > 1.2:
			continue
		allowed = minf(allowed, maxf(car.velocity.dot(-at.basis.z) + (gap - TRUCK_GAP) / 1.2, 0.0))
	return allowed


## LAN: where the host's trucks are. Small differences are made up gently, big ones at once.
@rpc("authority", "call_remote", "unreliable_ordered")
func _trucks_at(report: PackedFloat32Array) -> void:
	for i in mini(_trucks.size(), report.size() / 2):
		var truck := _trucks[i]
		truck.behind = wrapf(report[i * 2] - truck.s, -_length() * 0.5, _length() * 0.5)
		truck.speed = report[i * 2 + 1]
		if absf(truck.behind) > 15.0:
			truck.s += truck.behind
			truck.behind = 0.0


# =========================================================
# SMASHING
# =========================================================

func _physics_process(delta: float) -> void:
	_drive_trucks(delta)
	if not props.is_empty():
		for group in ["cars", "traffic"]:
			for car in get_tree().get_nodes_in_group(group):
				if car is CharacterBody3D:
					_check(car, delta)
	_move_pieces(delta)


func _check(car: CharacterBody3D, delta: float) -> void:
	var near: Array = _cells.get(_cell(car.global_position), [])
	if near.is_empty():
		return
	var flat := Vector3(car.velocity.x, 0.0, car.velocity.z)
	if flat.length() < HIT_SPEED:
		return
	var size := _size_of(car)
	var back := car.global_transform.affine_inverse()
	var travel := flat.length() * delta
	for index: int in near.duplicate():
		var prop := props[index]
		if prop["node"] == null or car.global_position.y + size[3] > prop["height"]:
			continue                       # already gone, or the car is flying over it
		var reach: float = prop["reach"] * 0.8
		var hit := false
		for k in (1 if prop["arm"] == Vector3.ZERO else 5):
			var at: Vector3 = prop["at"] + prop["arm"] * k * 0.25
			var p := back * Vector3(at.x, car.global_position.y, at.z)
			hit = hit or (absf(p.x) <= size[0] + reach and absf(p.z - size[2]) <= size[1] + reach + travel)
		if not hit:
			continue
		_smash(index, flat, car)
		var kept: float = PROPS[(prop["kind"] as String).get_slice(":", 0)][0]
		if car is CarController and car.is_multiplayer_authority():
			_slow(car, kept, flat.length(), prop["at"])


## Heavy cars plough through; light ones feel it more.
func _slow(car: CarController, kept: float, speed: float, at: Vector3) -> void:
	kept = 1.0 - (1.0 - kept) * clampf(1400.0 / maxf(car.mass, 1.0), 0.5, 1.4)
	car.velocity.x *= kept
	car.velocity.z *= kept
	car.take_damage(speed * (1.0 - kept) * 1.6, at + Vector3.UP * 0.3, true)
	if not car.is_ai:
		car.camera_shake(clampf((1.0 - kept) * speed * 0.06, 0.04, 0.3))


func _size_of(car: CharacterBody3D) -> Array:
	var id := car.get_instance_id()
	if not _bodies.has(id):
		var size := [0.5, 0.9, 0.0, -0.35]
		for child in car.get_children():
			if child is CollisionShape3D and (child as CollisionShape3D).shape is BoxShape3D:
				var box := ((child as CollisionShape3D).shape as BoxShape3D).size
				var at := (child as CollisionShape3D).position
				size = [box.x * 0.5, box.z * 0.5, at.z, at.y - box.y * 0.5 - 0.15]
				break
		_bodies[id] = size
	return _bodies[id]


func _smash(index: int, push: Vector3, car: Node3D) -> void:
	var prop := props[index]
	var node: MeshInstance3D = prop["node"]
	var at := node.global_transform
	prop["node"] = null
	node.queue_free()
	var speed := push.length()
	for entry in Models.model(prop["kind"])["pieces"]:
		if _pieces.size() >= PIECES_MAX:
			(_pieces.pop_front()["node"] as Node).queue_free()
		var piece := MeshInstance3D.new()
		piece.mesh = entry[0]
		piece.material_override = Models.material()
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(piece)
		piece.global_transform = Transform3D(at.basis, at * (entry[1] as Vector3))
		# Thrown forward, and away from the middle of the car.
		var aside := (piece.global_position - car.global_position).slide(push / speed)
		aside.y = 0.0
		_pieces.append({
			"node": piece, "low": maxf(entry[2], 0.02), "life": PIECE_LIFE + randf(),
			"v": push * randf_range(0.45, 1.05) + aside.limit_length(1.0) * speed * randf_range(0.05, 0.25)
					+ Vector3(randf_range(-1, 1), randf_range(1.5, 3.0) + minf(speed * 0.07, 4.0), randf_range(-1, 1)),
			"axis": Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1) + 0.01).normalized(),
			"spin": randf_range(4.0, 14.0),
		})
	_play(SOUNDS[PROPS[(prop["kind"] as String).get_slice(":", 0)][1]], at.origin, speed)
	# Whatever stood on top comes down too.
	for i in props.size():
		if props[i]["on"] == index and props[i]["node"] != null:
			_smash(i, push * 0.6, car)


func _play(stream: AudioStream, at: Vector3, speed: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var far := cam.global_position.distance_to(at) if cam else 0.0
	if far > 60.0:
		return
	var player := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	player.stream = stream
	player.volume_db = lerpf(-12.0, -3.0, clampf(speed / 40.0, 0.0, 1.0)) - far * 0.35
	player.pitch_scale = randf_range(0.88, 1.12)
	player.play()


func _move_pieces(delta: float) -> void:
	for i in range(_pieces.size() - 1, -1, -1):
		var piece := _pieces[i]
		var node: MeshInstance3D = piece["node"]
		piece["life"] -= delta
		if piece["life"] <= 0.0:
			node.queue_free()
			_pieces.remove_at(i)
			continue
		var v: Vector3 = piece["v"]
		if v == Vector3.ZERO:
			if piece["life"] < 0.5:
				node.global_position.y -= delta * 0.6      # sinks away
			continue
		v.y -= GRAVITY * delta
		node.global_position += v * delta
		node.global_basis = Basis(piece["axis"], piece["spin"] * delta) * node.global_basis
		var floor_y: float = _ground + piece["low"]
		if node.global_position.y < floor_y and v.y < 0.0:
			node.global_position.y = floor_y
			v = Vector3(v.x * 0.6, -v.y * 0.35, v.z * 0.6)
			piece["spin"] *= 0.55
			if v.length() < 1.2:
				v = Vector3.ZERO
		piece["v"] = v
