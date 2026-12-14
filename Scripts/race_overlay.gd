extends CanvasLayer
# Extra in-race UI added by main.gd in every mode:
#  - mini-map (top-right)
#  - WRONG WAY warning (top centre)
#  - controls card during the countdown for a player's first few races

const HudStyle = preload("res://Scripts/hud_style.gd")
const Minimap = preload("res://Scripts/minimap.gd")

const CONTROLS_HINT_RACES := 3
const WRONG_WAY_SECONDS := 1.0

var main_scene: Node = null

var root_control: Control
var minimap: Control
var wrong_way_label: Label
var controls_card: PanelContainer

var _minimap_ready := false
var _last_progress := 0.0
var _backwards_time := 0.0
var _controls_counted := false
var _card_time := 0.0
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

	# Controls card: shown only during the countdown.
	var started: bool = main_scene.get("race_started") == true
	if started and controls_card.visible:
		controls_card.visible = false
	if started and not _controls_counted:
		_controls_counted = true
		Global.count_race_for_controls_hint()

	_update_wrong_way(player, delta, started)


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
	card.add_theme_stylebox_override("panel", HudStyle.panel_box(10))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = controls_text()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", HudStyle.TEXT)
	card.add_child(label)
	return card


# Also used by the pause menu.
static func controls_text() -> String:
	var t := func(k: String) -> String: return Localization.translate(k)
	# Keyboard / gamepad (Xbox layout); see the input map in project.godot.
	return "%s  W / RT     %s  S / LT     %s  A D / %s\n%s  Shift / A     %s  Space / B     %s  Z / Y     %s  X / LB     %s  R / View     %s  Esc / Start" % [
		t.call("ctl_accelerate"), t.call("ctl_brake"), t.call("ctl_steer"), t.call("ctl_left_stick"),
		t.call("ctl_nitro"), t.call("ctl_drift"), t.call("ctl_camera"), t.call("ctl_rear_view"),
		t.call("ctl_reverse"), t.call("ctl_pause"),
	]
