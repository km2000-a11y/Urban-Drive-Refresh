extends CanvasLayer
## On-screen driving controls for touchscreens (autoload "TouchControls").
##
## Every button feeds an existing input action, so the cars, camera and pause menu
## need no touch-specific code. Shows on phones/tablets from the start; on a PC it
## appears once the screen is touched and hides again on keyboard or gamepad input.

const BASE_ALPHA := 0.32
const HELD_ALPHA := 0.62
const HIT_SLACK := 1.2            # touch radius allowance around each button

# id -> {action, label, r, group, pos}
var _buttons := {}
# touch index -> button id
var _touches := {}
var _touch_mode := false
var _player: Node = null
var _scan_timer := 0.0
var _overlay: Control


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_touch_mode = OS.has_feature("mobile")

	_overlay = Control.new()
	_overlay.name = "Overlay"
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)

	_define("left",    "turn_left",  "◀",     70, "steer")
	_define("right",   "turn_right", "▶",     70, "steer")
	_define("gas",     "accelerate", "GAS",   80, "")
	_define("brake",   "brake",      "BRAKE", 64, "")
	_define("nos",     "nos",        "NOS",   46, "")
	_define("drift",   "drift",      "DRIFT", 46, "")
	_define("reverse", "reverse",    "R",     36, "")
	_define("horn",    "horn",       "",      36, "")
	_define("cam",     "change_cam", "CAM",   32, "")
	_define("inside",  "interior_cam", "IN",  32, "")
	_define("up",      "gear_up",    "+",     36, "gears")
	_define("down",    "gear_down",  "–",     36, "gears")
	_define("rear",    "rear_view",  "REAR",  32, "")
	_define("emp",     "emp",        "EMP",   40, "")
	_define("pause",   "pause_menu", "II",    30, "always")

	get_viewport().size_changed.connect(_layout)
	_layout()


func _define(id: String, action: String, label: String, r: float, group: String) -> void:
	_buttons[id] = {"action": action, "label": label, "r": r, "group": group, "pos": Vector2.ZERO}


func _layout() -> void:
	var s := get_viewport().get_visible_rect().size
	var p := {
		"left":    Vector2(105, s.y - 115),
		"right":   Vector2(265, s.y - 115),
		"reverse": Vector2(90, s.y - 270),
		"horn":    Vector2(190, s.y - 255),
		"gas":     Vector2(s.x - 110, s.y - 125),
		"brake":   Vector2(s.x - 270, s.y - 95),
		"nos":     Vector2(s.x - 105, s.y - 290),
		"drift":   Vector2(s.x - 235, s.y - 235),
		"emp":     Vector2(s.x - 330, s.y - 245),
		"cam":     Vector2(55, s.y * 0.5 - 40),
		"inside":  Vector2(55, s.y * 0.5 - 120),
		"rear":    Vector2(55, s.y * 0.5 + 40),
		"up":      Vector2(s.x - 55, s.y * 0.5 - 60),
		"down":    Vector2(s.x - 140, s.y * 0.5 - 60),
		"pause":   Vector2(s.x * 0.5, 42),
	}
	for id in p:
		_buttons[id].pos = p[id]
	_overlay.queue_redraw()


# ---------------------------------------------------------------- state

func _process(delta: float) -> void:
	_scan_timer -= delta
	if _scan_timer <= 0.0:
		_scan_timer = 0.4
		_player = _find_player_car()

	var show := _touch_mode and _player != null
	if visible != show:
		visible = show
		if not show:
			_release_all()
	if visible:
		_overlay.queue_redraw()


## The player's car is the CarController that owns the active 3D camera.
func _find_player_car() -> Node:
	var cam := get_viewport().get_camera_3d()
	var n: Node = cam
	while n != null:
		if n is CarController:
			return n if not n.is_ai else null
		n = n.get_parent()
	return null


func _driving() -> bool:
	return is_instance_valid(_player) and _player.controls_enabled and not get_tree().paused


func _usable(id: String) -> bool:
	if not visible:
		return false
	if _buttons[id].group == "always":
		return true
	if not _driving():
		return false
	if _buttons[id].group == "gears":
		return Global.mechanical             # only in a car with a manual gearbox
	if id == "emp":
		return _player.has_method("_start_emp")
	return true


# ---------------------------------------------------------------- input

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if not _touch_mode:
			_touch_mode = true
			_scan_timer = 0.0
	elif event is InputEventKey or event is InputEventJoypadButton:
		if _touch_mode and not OS.has_feature("mobile"):
			_touch_mode = false
		return
	else:
		return

	if not visible:
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			var id := _hit(event.position, "")
			if id != "":
				_touches[event.index] = id
				_press(id)
				get_viewport().set_input_as_handled()
		elif _touches.has(event.index):
			var id: String = _touches[event.index]
			_touches.erase(event.index)
			_release(id)
			get_viewport().set_input_as_handled()

	elif event is InputEventScreenDrag and _touches.has(event.index):
		# A steering thumb can slide between left and right without lifting.
		var cur: String = _touches[event.index]
		if _buttons[cur].group == "steer":
			var id := _hit(event.position, "steer")
			if id != "" and id != cur:
				_touches[event.index] = id
				_release(cur)
				_press(id)
		get_viewport().set_input_as_handled()


func _hit(pos: Vector2, group: String) -> String:
	var best := ""
	var best_d := INF
	for id in _buttons:
		var b: Dictionary = _buttons[id]
		if group != "" and b.group != group:
			continue
		if not _usable(id):
			continue
		var d := pos.distance_to(b.pos)
		if d <= b.r * HIT_SLACK and d < best_d:
			best = id
			best_d = d
	return best


func _held(id: String) -> bool:
	return _touches.values().has(id)


func _press(id: String) -> void:
	# Only the first finger on a button presses it.
	if _touches.values().count(id) == 1:
		_send(_buttons[id].action, true)


func _release(id: String) -> void:
	if not _held(id):
		_send(_buttons[id].action, false)


## Sent as real input events, so both Input.is_action_* polling and
## event-based handlers (pause menu, EMP) see them.
func _send(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(ev)


func _release_all() -> void:
	var held := {}
	for id in _touches.values():
		held[id] = true
	_touches.clear()
	for id in held:
		_send(_buttons[id].action, false)


func _notification(what: int) -> void:
	# Don't leave the throttle stuck if the app loses focus mid-press.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_release_all()


# ---------------------------------------------------------------- drawing

func _draw_overlay() -> void:
	var font := ThemeDB.fallback_font
	for id in _buttons:
		if not _usable(id):
			continue
		var b: Dictionary = _buttons[id]
		var a := HELD_ALPHA if _held(id) else BASE_ALPHA
		var fill := Color(1, 1, 1, a * 0.55)
		if id == "gas":
			fill = Color(0.3, 0.9, 0.4, a)
		elif id == "brake":
			fill = Color(0.95, 0.3, 0.3, a)
		elif id == "nos":
			fill = Color(0.3, 0.6, 1.0, a)
		_overlay.draw_circle(b.pos, b.r, fill)
		_overlay.draw_arc(b.pos, b.r, 0, TAU, 48, Color(1, 1, 1, a + 0.2), 3.0, true)
		if id == "left" or id == "right":
			# Drawn, not a glyph: the game's fonts have no ◀ ▶ (they showed as boxes).
			var s: float = b.r * 0.38
			var dir := -1.0 if id == "left" else 1.0
			_overlay.draw_colored_polygon(PackedVector2Array([
				b.pos + Vector2(dir * s, 0),
				b.pos + Vector2(-dir * s * 0.7, -s),
				b.pos + Vector2(-dir * s * 0.7, s)]), Color(1, 1, 1, 0.9))
			continue
		if id == "horn":
			# A drawn horn, so there is no word to translate.
			var c: Vector2 = b.pos
			var ink := Color(1, 1, 1, 0.9)
			_overlay.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-15, -5), c + Vector2(-6, -5), c + Vector2(5, -14),
				c + Vector2(5, 14), c + Vector2(-6, 5), c + Vector2(-15, 5)]), ink)
			_overlay.draw_arc(c + Vector2(5, 0), 7.0, -1.0, 1.0, 12, ink, 2.5, true)
			_overlay.draw_arc(c + Vector2(5, 0), 13.0, -1.0, 1.0, 16, ink, 2.5, true)
			continue
		var size := int(clamp(b.r * 0.42, 14, 30))
		var w := font.get_string_size(b.label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		_overlay.draw_string(font, b.pos + Vector2(-w * 0.5, size * 0.35), b.label,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1, 1, 1, 0.9))
