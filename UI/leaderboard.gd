extends CanvasLayer
# Results card after every race: title, finishing order (or the Radar Race speed),
# money won, and the championship prizes when the race decided one.

const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")
const TrackMap = preload("res://UI/track_map.gd")

const WIN_SOUND = preload("res://Audio/SFX/Victory Lap.mp3")
const LOSE_SOUND = preload("res://Audio/SFX/Game Over.mp3")
const ROW_COLUMNS := [44, 230, 290, 130, 110]

@onready var player := $AudioStreamPlayer

var title_label: Label
var event_label: Label
var entries: VBoxContainer
var money_label: Label
var prize_card: PanelContainer
var prize_label: Label
var quit_button: Button
var _results_shown := false   # show_results can be reached twice in one finish; pay out once

func _ready() -> void:
	layer = 50   # over the HUD, under the touch controls
	var root := Control.new()
	add_child(root)
	HudStyle.fill_screen(root)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.035, 0.045, 0.86)
	root.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var box := Kit.vbox(5)
	root.add_child(box)
	HudStyle.place(box, 0.5, 0.0, 900, 590, 0, 28)
	title_label = Kit.label("", 48, HudStyle.TEXT, true)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title_label)
	event_label = Kit.label("", 20, HudStyle.MUTED)
	event_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.stretch(event_label)
	box.add_child(event_label)
	var card := Kit.card(22)
	box.add_child(card)
	entries = Kit.vbox(3)
	card.add_child(entries)
	money_label = Kit.label("", 24, Kit.GOLD, true)
	money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(money_label)
	prize_card = Kit.card(16)
	prize_card.add_theme_stylebox_override("panel", Kit.box(Color(Kit.GOLD, 0.12), Kit.GOLD))
	prize_card.visible = false
	box.add_child(prize_card)
	prize_label = Kit.label("", 18, HudStyle.TEXT)
	prize_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prize_card.add_child(prize_label)

	var retry := Kit.button(Kit.tr_key("retry"), _on_retry_btn_pressed, 24)
	retry.name = "RetryBtn"
	root.add_child(retry)
	HudStyle.place(retry, 0.5, 1.0, 280, 56, 0, 28)
	retry.offset_left -= 150
	retry.offset_right -= 150
	quit_button = Kit.button(Kit.tr_key("continue"), _on_quit_btn_pressed, 24, true)
	quit_button.name = "QuitBtn"
	root.add_child(quit_button)
	HudStyle.place(quit_button, 0.5, 1.0, 280, 56, 0, 28)
	quit_button.offset_left += 150
	quit_button.offset_right += 150

func show_results(player_won: bool) -> void:
	if _results_shown:
		return
	_open(player_won)
	# Already sorted by the race managers: position, driver, car, time, gap to the winner.
	var raw: Array = RaceResults.results
	var winner_time: int = int(raw[0].get("time", 0)) if raw.size() > 0 else 0
	for i: int in raw.size():
		var r: Dictionary = raw[i]
		var t: int = int(r.get("time", 0))
		_add_row([
			str(i + 1),
			str(r["name"]),
			str(r["car"]),
			_format_time(t) if t > 0 else "",
			"" if i == 0 else "+%.2f" % (float(t - winner_time) / 1000.0),
		], r["name"] == "Player")
	entries.get_parent().visible = not raw.is_empty()

func show_radar_result(player_won: bool, speed: String, target: String) -> void:
	if _results_shown:
		return
	_open(player_won)
	_add_row(["", Kit.tr_key("stat_speed"), speed], true)
	_add_row(["", Kit.tr_key("target"), target], false)

func _open(player_won: bool) -> void:
	_results_shown = true
	player.stream = WIN_SOUND if player_won else LOSE_SOUND
	player.play()
	title_label.text = Kit.tr_key("you_win" if player_won else "you_lose")
	title_label.add_theme_color_override("font_color", HudStyle.ACCENT if player_won else HudStyle.TEXT)
	event_label.text = "%s  ·  %s" % [Kit.mode_name(Modes.mode), TrackMap.display_name(TrackName.track_name)]
	money_label.text = ""
	Kit.clear(entries)

	if GameMode.game_mode == "Road Challenge":
		var left: int = 5 - int(RoadChallengeSave.progress[RoadChallengeState.active_group])
		title_label.text = "%s  %d / 5" % [Kit.tr_key("races_left"), left] if left > 0 else Kit.tr_key("challenge_complete")
	elif GameMode.game_mode == "Club Cups":
		var cup := ChampionshipState.active_cup
		event_label.text = "%s  %d/%d  ·  %s" % [Kit.tr_key(cup), ClubCups.events_done(cup), ClubCups.get_events(cup).size(), event_label.text]
		if player_won:
			Cars.add_money(ClubCups.RACE_WIN_REWARD)
			money_label.text = "%s  %s      %s  %s" % [
				Kit.tr_key("reward"), Kit.money(ClubCups.RACE_WIN_REWARD),
				Kit.tr_key("balance"), Kit.money(Cars.player_money)]
	money_label.visible = money_label.text != ""
	visible = true
	quit_button.grab_focus()

# The race decided a championship: its prizes, in gold.
func show_reward(text: String) -> void:
	prize_label.text = text
	prize_card.visible = true

func _add_row(cells: Array, highlight: bool) -> void:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", Kit.box(Color(HudStyle.ACCENT, 0.16) if highlight else Color.TRANSPARENT, Color.TRANSPARENT, HudStyle.ACCENT if highlight else Color.TRANSPARENT, 8))
	var line := Kit.hbox(8)
	row.add_child(line)
	for c in cells.size():
		var l := Kit.label(cells[c], 20, HudStyle.TEXT if highlight or c < 4 else HudStyle.MUTED)
		l.custom_minimum_size.x = ROW_COLUMNS[c]
		l.clip_text = true
		if c >= 3:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(l)
	entries.add_child(row)

func _format_time(ms: int) -> String:
	return "%d:%05.2f" % [ms / 60000, (ms % 60000) / 1000.0]

func _on_retry_btn_pressed() -> void:
	get_tree().reload_current_scene()

func _on_quit_btn_pressed() -> void:
	match GameMode.game_mode:
		"Road Challenge":
			get_tree().change_scene_to_file("res://UI/main_menu.tscn")
		"Club Cups":
			get_tree().change_scene_to_file("res://UI/championships.tscn")
		_:
			get_tree().change_scene_to_file("res://UI/mode_select.tscn")
