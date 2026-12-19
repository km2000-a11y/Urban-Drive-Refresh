extends CanvasLayer

@onready var title_label: Label = $Control/Panel/TitleLabel
@onready var entries: VBoxContainer = $Control/VBoxContainer
@onready var retry_button: Button = $Control/RetryBtn
@onready var quit_button: Button = $Control/QuitBtn
@onready var player :=$AudioStreamPlayer
const WIN_SOUND = preload("res://Audio/SFX/Victory Lap.mp3")
const LOSE_SOUND = preload("res://Audio/SFX/Game Over.mp3")
const HudStyle = preload("res://UI/hud_style.gd")

var _results_shown := false   # show_results can be reached twice in one finish; pay out once

func _ready() -> void:
	_layout()

# Centred results card instead of fixed 1280x720 pixel positions.
func _layout() -> void:
	HudStyle.fill_screen($Control)
	var panel: Panel = $Control/Panel
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := StyleBoxFlat.new()
	dim.bg_color = Color(0.03, 0.035, 0.045, 0.88)
	panel.add_theme_stylebox_override("panel", dim)

	HudStyle.style_label(title_label, 64, HudStyle.TEXT, 0)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HudStyle.place(title_label, 0.5, 0.0, 900, 80, 0, 56)

	entries.add_theme_constant_override("separation", 6)
	HudStyle.place(entries, 0.5, 0.5, 820, 360, 0, 0)
	entries.offset_top -= 20
	entries.offset_bottom -= 20

	HudStyle.place(retry_button, 0.5, 1.0, 260, 56, 0, 48)
	retry_button.offset_left -= 140
	retry_button.offset_right -= 140
	HudStyle.place(quit_button, 0.5, 1.0, 260, 56, 0, 48)
	quit_button.offset_left += 140
	quit_button.offset_right += 140

	var money: Label = $Control/Panel/MoneyLabel
	money.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HudStyle.place(money, 0.5, 0.0, 600, 60, 0, 140)

func show_results(player_won: bool) -> void:
	if _results_shown:
		return
	_results_shown = true
	# Title\
	print(ClubCups.career_progress)
	if player_won:
		player.stream = WIN_SOUND
		player.play()
	else:
		player.stream = LOSE_SOUND
		player.play()
	if player_won:
		Localization.set_text(title_label, "YOU WIN!")
	else:
		Localization.set_text(title_label, "YOU LOSE!")
	if player_won and GameMode.game_mode=="Club Cups":
		ClubCups.save_progress()


	# Road Challenge
	if GameMode.game_mode == "Road Challenge":
		var group := RoadChallengeState.active_group
		var done: int = RoadChallengeSave.progress[group]
		var left: int = 5 - done

		if left > 0:
			Localization.set_text(title_label, "Races left: %d / 5" % left)
		else:
			Localization.set_text(title_label, "Challenge Complete!")


	# Clear old entries
	for child in entries.get_children():
		child.queue_free()

	# Get raw results
	# Already sorted by _end_race()
	var raw: Array = RaceResults.results


	# Display sorted results: position, driver, car, time, gap to the winner.
	var winner_time: int = int(raw[0].get("time", 0)) if raw.size() > 0 else 0
	for i: int in raw.size():
		var r: Dictionary = raw[i]
		var is_player: bool = r["name"] == "Player"
		var t: int = int(r.get("time", 0))
		var gap := "" if i == 0 else "+%.2f" % (float(t - winner_time) / 1000.0)
		entries.add_child(_result_row([
			"%d" % (i + 1),
			str(r["name"]),
			str(r["car"]),
			_format_time(t) if t > 0 else "",
			gap,
		], is_player))

	retry_button.grab_focus()

	# Club Cups reward
	if player_won and GameMode.game_mode == "Club Cups":
		Cars.add_money(ClubCups.RACE_WIN_REWARD)
		var money_label: Label = $Control/Panel/MoneyLabel
		Localization.set_text(money_label, "Reward: $%d\nBalance: $%d" % [ClubCups.RACE_WIN_REWARD, Cars.player_money])

	visible = true


const ROW_COLUMNS := [44, 200, 300, 140, 110]

func _result_row(cells: Array, highlight: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	for c in range(cells.size()):
		var l := Label.new()
		l.text = cells[c]
		l.custom_minimum_size.x = ROW_COLUMNS[c]
		l.clip_text = true
		l.add_theme_font_size_override("font_size", 22)
		if c >= 3:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if highlight:
			l.add_theme_color_override("font_color", HudStyle.ACCENT)
		elif c == 4:
			l.add_theme_color_override("font_color", HudStyle.MUTED)
		row.add_child(l)
	return row

func _format_time(ms: int) -> String:
	var total_seconds: float = ms / 1000.0
	var minutes: int = int(total_seconds / 60)
	var seconds: float = total_seconds - minutes * 60
	return "%02d:%05.2f" % [minutes, seconds]


func _on_retry_btn_pressed() -> void:
	reset()
	get_tree().reload_current_scene()


func _on_quit_btn_pressed() -> void:
	reset()
	if GameMode.game_mode == "Road Challenge":
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")
	else:
		get_tree().change_scene_to_file("res://UI/mode_select.tscn")


func reset() -> void:
	_results_shown = false
	title_label.text = ""
	for child in entries.get_children():
		child.queue_free()
	visible = false
func show_reward(text: String):
	if has_node("Control/Panel/RewardLabel"):
		$Control/Panel/RewardLabel.text = text
		$Control/Panel/RewardLabel.visible = true
