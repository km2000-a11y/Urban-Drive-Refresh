extends CanvasLayer
# Extra in-race UI added by main.gd in every mode:
#  - mini-map (top-right)
#  - WRONG WAY warning (top centre)
#  - drift points (centre, under the warnings)
#  - controls card during the countdown for a player's first few races

const HudStyle = preload("res://UI/hud_style.gd")
const Minimap = preload("res://UI/minimap.gd")

const CONTROLS_HINT_RACES := 3
const WRONG_WAY_SECONDS := 1.0

var main_scene: Node = null

var root_control: Control
var minimap: Control
var wrong_way_label: Label
var _controls_label: Label
var controls_card: PanelContainer
var drift_label: Label
var shift_label: Label          # "Gear up  K" when a manual car is held on the limiter

var _minimap_ready := false
var _last_progress := 0.0
var _backwards_time := 0.0
var _controls_counted := false
var _card_time := 0.0
var _limiter_time := 0.0
const SHIFT_HINT_SECONDS := 0.8
const CONTROLS_CARD_MAX_SECONDS := 8.0   # modes without a countdown (free drive) still hide it


func _ready() -> void:
	layer = 5

	root_control = Control.new()
	add_child(root_control)
	HudStyle.fill_screen(root_control)

	minimap = Control.new()
	minimap.set_script(Minimap)
	root_control.add_child(minimap)
	HudStyle.place(minimap, 1.0, 0.0, 220, 220)
	minimap.visible = false   # shown once the track's waypoints are known

	wrong_way_label = Label.new()
	root_control.add_child(wrong_way_label)
	HudStyle.style_label(wrong_way_label, 52, HudStyle.DANGER, 12)
	wrong_way_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HudStyle.place(wrong_way_label, 0.5, 0.0, 640, 64, 0, 40)
	wrong_way_label.visible = false

	drift_label = Label.new()
	root_control.add_child(drift_label)
	HudStyle.style_label(drift_label, 40, HudStyle.TEXT, 10)
	drift_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HudStyle.place(drift_label, 0.5, 0.0, 640, 56, 0, 150)
	drift_label.visible = false

	shift_label = Label.new()
	root_control.add_child(shift_label)
	HudStyle.style_label(shift_label, 32, HudStyle.WARNING, 10)
	shift_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HudStyle.place(shift_label, 0.5, 0.0, 640, 48, 0, 210)
	shift_label.visible = false

	controls_card = _build_controls_card()
	root_control.add_child(controls_card)
	HudStyle.place(controls_card, 0.5, 1.0, 760, 92, 0, 40)
	controls_card.visible = Global.controls_hint_races < CONTROLS_HINT_RACES


func _process(delta: float) -> void:
	if main_scene == null:
		return

	_card_time += delta
	if controls_card.visible and _card_time > CONTROLS_CARD_MAX_SECONDS:
		controls_card.visible = false
		if not _controls_counted:
			_controls_counted = true
			Global.count_race_for_controls_hint()
	var player = main_scene.get("player_car")
	if not (player is CarController) or not is_instance_valid(player):
		return

	if not _minimap_ready and not player.waypoints.is_empty():
		var track := main_scene.get_node_or_null(TrackName.track_name)
		var wp_root: Node3D = null
		if track:
			wp_root = track.find_child("Waypoints", true, false) as Node3D
		minimap.setup(wp_root, player)
		minimap.visible = wp_root != null
		_minimap_ready = true

	if controls_card.visible:
		_controls_label.text = controls_text()
	# Controls card: shown only during the countdown.
	var started: bool = main_scene.get("race_started") == true
	if started and controls_card.visible:
		controls_card.visible = false
	if started and not _controls_counted:
		_controls_counted = true
		Global.count_race_for_controls_hint()

	_update_wrong_way(player, delta, started)
	_update_drift(player)
	_update_shift_hint(player, delta)


# A manual does not shift by itself: say so when the driver sits on the limiter.
func _update_shift_hint(player: CarController, delta: float) -> void:
	_limiter_time = _limiter_time + delta if player.controls_enabled and player.wants_higher_gear() else 0.0
	shift_label.visible = _limiter_time > SHIFT_HINT_SECONDS
	if shift_label.visible:
		shift_label.text = "%s  %s" % [Localization.translate("ctl_gear_up"), "+" if TouchControls.visible else "K / D-pad +"]


# Points climb while sliding, turn gold when banked, red when a wall takes them.
func _update_drift(player: CarController) -> void:
	var running := player.drift_points >= 10.0
	drift_label.visible = (running or player.drift_result_time > 0.0) and not player.race_finished
	if not drift_label.visible:
		return
	var title := Localization.translate("ctl_drift")
	drift_label.modulate.a = 1.0
	if running:
		drift_label.text = "%s  %d  ×%d" % [title, int(player.drift_points), player.drift_multiplier]
		drift_label.add_theme_color_override("font_color", HudStyle.ACCENT if player.drift_multiplier >= 3 else HudStyle.TEXT)
	else:
		drift_label.text = "%s  %s%d" % [title, "−" if player.drift_lost else "+", player.drift_banked]
		drift_label.add_theme_color_override("font_color", HudStyle.DANGER if player.drift_lost else HudStyle.WARNING)
		drift_label.modulate.a = clampf(player.drift_result_time * 2.0, 0.0, 1.0)


# Wrong way = moving backwards along the waypoint loop for a second.
func _update_wrong_way(player: CarController, delta: float, started: bool) -> void:
	if not started or player.waypoints.is_empty() or player.race_finished:
		wrong_way_label.visible = false
		return

	var prog := player.get_race_progress()
	var dp := prog - _last_progress
	_last_progress = prog

	if player.current_speed > 15.0 and dp < -0.0005:
		_backwards_time += delta
	elif dp > 0.0005:
		_backwards_time = 0.0

	wrong_way_label.visible = _backwards_time > WRONG_WAY_SECONDS
	if wrong_way_label.visible:
		wrong_way_label.text = Localization.translate("wrong_way")
		wrong_way_label.modulate.a = 0.55 + 0.45 * absf(sin(Time.get_ticks_msec() * 0.008))


func _build_controls_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", HudStyle.panel_box())
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = controls_text()
	_controls_label = label
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", HudStyle.TEXT)
	card.add_child(label)
	return card


# Also used by the pause menu. The gear keys only work in a car with a manual gearbox.
static func controls_text() -> String:
	var t := func(k: String) -> String: return Localization.translate(k)
	# Keyboard / gamepad (Xbox layout); see the input map in project.godot.
	var gears := "     %s  K / D-pad +     %s  N / D-pad −" % [t.call("ctl_gear_up"), t.call("ctl_gear_down")] if Global.mechanical else ""
	return "%s  W / RT     %s  S / LT     %s  A D / %s     %s  H / X\n%s  Shift / A     %s  Space / B     %s  Z / Y     %s  X / LB     %s  R / View     %s  Esc / Start\n%s  I / R3%s" % [
		t.call("ctl_accelerate"), t.call("ctl_brake"), t.call("ctl_steer"), t.call("ctl_left_stick"), t.call("ctl_horn"),
		t.call("ctl_nitro"), t.call("ctl_drift"), t.call("ctl_camera"), t.call("ctl_rear_view"),
		t.call("ctl_reverse"), t.call("ctl_pause"),
		t.call("ctl_interior"), gears,
	]
