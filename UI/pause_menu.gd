extends CanvasLayer

const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")

var resume_button: Button
var volume_label: Label
var song_label: Label
var unit_buttons := {}
var gearbox_buttons := {}

var is_paused := false
var volume := 40
# Same file as the main menu, so both volume controls agree.
# (This used to be settings.cfg, which Localization overwrites when saving the language.)
const SETTINGS_FILE = "user://volume.cfg"
var song_buttons: Array[Button] = []
var shuffle_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	load_settings()              # ⭐ Load saved volume on ready
	_build_layout()
	update_volume_label()
	apply_volume()

# Resume / retry / quit on the left, sound, units and controls on the right.
func _build_layout() -> void:
	layer = 50   # over the HUD, under the touch controls
	var root := Control.new()
	add_child(root)
	HudStyle.fill_screen(root)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.035, 0.045, 0.88)
	root.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Kit.add_title(root, Kit.tr_key("paused"))

	var menu := Kit.vbox(12)
	root.add_child(menu)
	HudStyle.place(menu, 0.0, 0.0, 400, 220, Kit.MARGIN, 130)
	resume_button = Kit.button(Kit.tr_key("resume"), _on_resume_btn_pressed, 26, true)
	resume_button.name = "ResumeBtn"
	var retry := Kit.button(Kit.tr_key("retry"), _on_retry_btn_pressed, 26)
	retry.name = "RetryBtn"
	var quit := Kit.button(Kit.tr_key("quit"), _on_quit_btn_pressed, 26)
	quit.name = "QuitBtn"
	for b in [resume_button, retry, quit]:
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 60
		menu.add_child(b)

	var card := Kit.card(26)
	root.add_child(card)
	HudStyle.place(card, 0.0, 0.0, 720, 454, 512, 130)
	var box := Kit.vbox(16)
	card.add_child(box)
	volume_label = Kit.label("", 20)
	box.add_child(volume_label)
	var slider := HSlider.new()
	slider.max_value = 100
	slider.step = 5
	slider.value = volume
	slider.custom_minimum_size.y = 24
	slider.value_changed.connect(_on_volume_changed)
	box.add_child(slider)
	var units := Kit.hbox(12)
	box.add_child(units)
	for unit in ["kmh", "mph"]:
		var b := Kit.button("km/h" if unit == "kmh" else "mph", _set_unit.bind(unit), 20)
		b.custom_minimum_size = Vector2(150, 46)
		units.add_child(b)
		unit_buttons[unit] = b
	_mark_unit()
	units.add_child(VSeparator.new())
	for mechanical in [false, true]:
		var b := Kit.button(Kit.tr_key("gearbox_mechanical" if mechanical else "gearbox_automatic"), _set_gearbox.bind(mechanical), 20)
		b.custom_minimum_size = Vector2(150, 46)
		units.add_child(b)
		gearbox_buttons[mechanical] = b
	_mark_gearbox()
	song_label = Kit.label("", 20)
	box.add_child(song_label)
	var songs := Kit.hbox(12)
	box.add_child(songs)
	songs.add_child(_song_button("«   J", -1))
	songs.add_child(_song_button("L   »", 1))
	shuffle_button = Kit.button(Kit.tr_key("shuffle_songs"), _on_shuffle_pressed, 20)
	shuffle_button.custom_minimum_size = Vector2(220, 46)
	songs.add_child(shuffle_button)
	var list := GridContainer.new()
	list.columns = 3
	list.add_theme_constant_override("h_separation", 12)
	list.add_theme_constant_override("v_separation", 12)
	box.add_child(list)
	for i in MusicManager.race_tracks.size():
		var b := Kit.button(MusicManager.song_title(i), _on_song_pressed.bind(i), 19)
		b.custom_minimum_size.y = 46
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_child(b)
		song_buttons.append(b)

	var controls := Kit.label(preload("res://UI/race_overlay.gd").controls_text(), 17, HudStyle.MUTED)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(controls)
	HudStyle.place(controls, 0.5, 1.0, 1184, 80, 0, 30)

func _song_button(text: String, step: int) -> Button:
	var b := Kit.button(text, _change_song.bind(step), 20)
	b.custom_minimum_size = Vector2(150, 46)
	return b

func _change_song(step: int) -> void:
	if step < 0:
		MusicManager.previous_track()
	else:
		MusicManager.next_track()
	update_song_label()

func _on_song_pressed(index: int) -> void:
	MusicManager.play_track(index)
	update_song_label()

func _on_shuffle_pressed() -> void:
	MusicManager.enable_random_music()
	update_song_label()

func _process(_delta: float) -> void:
	if not is_paused:
		return
	if Input.is_action_just_pressed("previous_song"):
		_change_song(-1)
	if Input.is_action_just_pressed("next_song"):
		_change_song(1)

func toggle_pause():
	is_paused = !is_paused
	get_tree().paused = is_paused
	visible = is_paused

	if is_paused:
		update_song_label()
		_mark_gearbox()          # K or N may have switched it
		resume_button.grab_focus()
func _on_resume_btn_pressed() -> void:
	toggle_pause()

func _on_retry_btn_pressed() -> void:
	get_tree().paused = false

	# NORMAL RACE
	if Modes.mode == "Normal Race":
		if NormalRaceManager:
			NormalRaceManager.race_active = false
			NormalRaceManager.player_car = null
			NormalRaceManager.ai_cars.clear()
		get_tree().reload_current_scene()
		return

	# DUEL
	if Modes.mode == "Duel":
		if DuelManager:
			DuelManager.duel_active = false
			DuelManager.player_car = null
			DuelManager.ai_car = null
		get_tree().reload_current_scene()
		return

	# ELIMINATION
	if Modes.mode == "Elimination":
		if EliminationManager:
			EliminationManager.race_active = false
			EliminationManager.player_car = null
			EliminationManager.ai_cars.clear()
		get_tree().reload_current_scene()
		return

	# COP CHASE
	if Modes.mode == "Cop Chase":
		if CopChaseManager:
			CopChaseManager.reset()
		get_tree().reload_current_scene()
		return

	# ANY OTHER MODE
	get_tree().reload_current_scene()

func _on_quit_btn_pressed() -> void:
	get_tree().paused = false
	if GameMode.game_mode == "Club Cups":
		get_tree().change_scene_to_file("res://UI/championships.tscn")
		return
	ChampionshipState.reset()
	GameMode.game_mode = ""
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")

func _on_volume_changed(value: float) -> void:
	volume = int(value)
	update_volume_label()
	apply_volume()
	save_settings()              # ⭐ Save when volume changes

func update_volume_label():
	volume_label.text = "%s: %d%%" % [
		Localization.translate("volume"),
		volume
	]

func apply_volume():
	var linear := float(volume) / 100.0
	AudioServer.set_bus_volume_db(0, linear_to_db(linear))

# ⭐ SPEED UNIT SLIDER — rewritten cleanly

func _set_unit(unit: String) -> void:
	SpeedSettings.set_unit(unit)
	Global.speed_unit = SpeedSettings.get_unit_label()
	Global.speed = SpeedSettings.convert_speed(Global.speed)
	Localization.refresh_ui()
	_mark_unit()

func _mark_unit() -> void:
	for unit in unit_buttons:
		Kit.mark_selected(unit_buttons[unit], SpeedSettings.SPEED_UNIT == unit)

# Automatic or mechanical gearbox: for the car on the road now and for the next races.
func _set_gearbox(mechanical: bool) -> void:
	SpeedSettings.set_mechanical(mechanical)
	Global.mechanical = mechanical
	for car in get_tree().get_nodes_in_group("cars"):
		if car is CarController and not car.is_ai:
			car.mechanical = mechanical
	_mark_gearbox()

func _mark_gearbox() -> void:
	for mechanical in gearbox_buttons:
		Kit.mark_selected(gearbox_buttons[mechanical], Global.mechanical == mechanical)

# --- SAVE & LOAD FUNCTIONS ---

func save_settings():
	var config = ConfigFile.new()
	config.load(SETTINGS_FILE) # Load existing settings first so we don't overwrite other data if you expand later
	config.set_value("audio", "volume", volume)
	config.save(SETTINGS_FILE)

func load_settings():
	var config = ConfigFile.new()
	var err = config.load(SETTINGS_FILE)
	if err == OK:
		volume = config.get_value("audio", "volume", 40)
func update_song_label() -> void:
	song_label.text = "♪ " + MusicManager.song_title(MusicManager.current_track_index)
	for i in song_buttons.size():
		Kit.mark_selected(song_buttons[i], i == MusicManager.current_track_index)
	Kit.mark_selected(shuffle_button, not MusicManager.user_selected_track)
