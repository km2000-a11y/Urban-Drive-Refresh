extends Control
# Simple north-up track map: the waypoint loop as a line, cars as dots.
# The player's dot is larger and in the accent colour.

const HudStyle = preload("res://Scripts/hud_style.gd")

var waypoint_root: Node3D = null
var player: Node3D = null

var _points: PackedVector2Array = PackedVector2Array()
var _min := Vector2.ZERO
var _scale := 1.0
var _offset := Vector2.ZERO
const PAD := 14.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_rebuild)


func setup(wp_root: Node3D, player_car: Node3D) -> void:
	waypoint_root = wp_root
	player = player_car
	_rebuild()


func _rebuild() -> void:
	_points.clear()
	if waypoint_root == null:
		return

	var wps: Array = waypoint_root.get_children()
	# Same order the cars use: WP1, WP2, ... (numbers, not text order)
	wps.sort_custom(func(a, b): return _wp_num(a) < _wp_num(b))

	var raw: Array[Vector2] = []
	for wp in wps:
		if wp is Node3D:
			raw.append(Vector2(wp.global_position.x, wp.global_position.z))
	if raw.size() < 2:
		return

	var lo := raw[0]
	var hi := raw[0]
	for p in raw:
		lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.y))
		hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.y))

	var span := hi - lo
	var avail := size - Vector2(PAD * 2.0, PAD * 2.0)
	_scale = minf(avail.x / maxf(span.x, 1.0), avail.y / maxf(span.y, 1.0))
	_min = lo
	# Centre the map in the box.
	_offset = Vector2(PAD, PAD) + (avail - span * _scale) / 2.0

	for p in raw:
		_points.append(_to_map(p))
	_points.append(_points[0])


func _wp_num(n: Node) -> int:
	var s := String(n.name).to_upper()
	if s.begins_with("WP"):
		s = s.substr(2)
	return int(s) if s.is_valid_int() else 9999


func _to_map(world_xz: Vector2) -> Vector2:
	return _offset + (world_xz - _min) * _scale


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_style_box(HudStyle.panel_box(10), Rect2(Vector2.ZERO, size))
	if _points.size() < 3:
		return

	draw_polyline(_points, Color(1, 1, 1, 0.75), 3.0, true)

	for node in get_tree().get_nodes_in_group("cars"):
		if not (node is Node3D) or node == player:
			continue
		var p := _to_map(Vector2(node.global_position.x, node.global_position.z))
		var col := Color(0.35, 0.6, 1.0) if Modes.mode == "Cop Chase" else Color(1, 1, 1, 0.9)
		draw_circle(p, 4.0, col)

	if is_instance_valid(player):
		var pp := _to_map(Vector2(player.global_position.x, player.global_position.z))
		draw_circle(pp, 7.0, Color.BLACK)
		draw_circle(pp, 5.5, HudStyle.ACCENT)
