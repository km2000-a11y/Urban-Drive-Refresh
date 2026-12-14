extends CanvasLayer

const HudStyle = preload("res://Scripts/hud_style.gd")

var volume := 40
const SETTINGS_FILE = "user://volume.cfg"

var master_slider: HSlider
var volume_label: Label

func _ready():
	load_settings()              # Load the saved volume when the scene starts
	MusicManager.play_menu_music()
	_build_layout()
	update_volume_label()
	apply_volume()

# =========================================================
# LAYOUT
# Title + a left-aligned column of mode buttons, settings at the bottom-left,
# speed stripes on the right. Replaces five full-width default buttons at the
# top of an empty screen.
# =========================================================
func _build_layout() -> void:
	var root: Control = $Control
	volume_label = $Control/VolumeLabel
	HudStyle.fill_screen(root)
	root.mouse_filter = Control.MOUSE_FILTER_PASS

	var bg := ColorRect.new()
	bg.color = Color("#0E1014")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	root.move_child(bg, 0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_add_speed_stripes(root)

	var title := Label.new()
	title.text = "URBAN DRIVE"
	root.add_child(title)
	HudStyle.style_label(title, 88, HudStyle.ACCENT, 0)
	HudStyle.place(title, 0.0, 0.0, 900, 104, 72, 28)

	# Mode buttons
	var menu: VBoxContainer = $Control/VBoxContainer
	menu.add_theme_constant_override("separation", 10)
	HudStyle.place(menu, 0.0, 0.0, 440, 5 * 54 + 4 * 10, 72, 196)
	for b in menu.get_children():
		if b is Button:
			b.add_theme_font_size_override("font_size", 26)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.custom_minimum_size.y = 54
			_style_menu_button(b)

	# Old +/- volume buttons are replaced by sliders below.
	$Control/VolUp.visible = false
	$Control/VolDown.visible = false

	var settings := VBoxContainer.new()
	settings.add_theme_constant_override("separation", 6)
	root.add_child(settings)
	# Settings sit in their own column to the right of the mode buttons.
	HudStyle.place(settings, 0.0, 1.0, 360, 230, 580, 40)

	var vol_label: Label = volume_label
	vol_label.reparent(settings)
	vol_label.add_theme_font_size_override("font_size", 18)
	vol_label.add_theme_color_override("font_color", HudStyle.MUTED)
	master_slider = _slider(volume, func(v): _on_master_changed(int(v)))
	settings.add_child(master_slider)

	settings.add_child(_caption("music_volume"))
	settings.add_child(_slider(Global.music_volume, func(v): Global.set_music_volume(int(v))))

	settings.add_child(_caption("engine_volume"))
	settings.add_child(_slider(Global.engine_volume, func(v): Global.set_engine_volume(int(v))))

	settings.add_child(_caption("ai_difficulty"))
	var diff := OptionButton.new()
	diff.add_item(Localization.translate("easy"), 0)
	diff.add_item(Localization.translate("normal"), 1)
	diff.add_item(Localization.translate("hard"), 2)
	diff.select(Global.ai_difficulty)
	diff.item_selected.connect(func(i): Global.set_ai_difficulty(i))
	settings.add_child(diff)

	# Keyboard / gamepad: start on the first visible mode button.
	for b in menu.get_children():
		if b is Button and b.visible:
			b.grab_focus()
			break

# Mode buttons: more left padding and an accent bar on hover / focus.
func _style_menu_button(b: Button) -> void:
	for state in ["normal", "hover", "pressed", "focus"]:
		var base := b.get_theme_stylebox(state)
		if base == null:
			continue
		var sb := base.duplicate() as StyleBox
		sb.content_margin_left = 28
		if sb is StyleBoxFlat and state in ["hover", "focus"]:
			(sb as StyleBoxFlat).border_width_left = 6
			(sb as StyleBoxFlat).border_color = HudStyle.ACCENT
		b.add_theme_stylebox_override(state, sb)

func _caption(key: String) -> Label:
	var l := Label.new()
	l.text = Localization.translate(key)
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", HudStyle.MUTED)
	return l

func _slider(value: int, on_change: Callable) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = 100
	s.step = 5
	s.value = value
	s.custom_minimum_size = Vector2(360, 20)
	s.value_changed.connect(on_change)
	return s

func _on_master_changed(v: int) -> void:
	volume = v
	update_volume_label()
	apply_volume()
	save_settings()

# Three slanted accent stripes on the right: cheap motion without art.
func _add_speed_stripes(root: Control) -> void:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(holder)
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var widths := [70.0, 38.0, 18.0]
	var alphas := [0.9, 0.55, 0.3]
	var x := 0.0
	for i in range(3):
		var stripe := Polygon2D.new()
		var w: float = widths[i]
		stripe.polygon = PackedVector2Array([
			Vector2(x + 220, 0), Vector2(x + 220 + w, 0),
			Vector2(x + w, 2000), Vector2(x, 2000)])
		stripe.color = Color(HudStyle.ACCENT, alphas[i])
		holder.add_child(stripe)
		x += w + 26.0
	# Anchor the stripes to the right edge as the window resizes.
	holder.resized.connect(func():
		for s in holder.get_children():
			(s as Polygon2D).position.x = holder.size.x - 420.0)
	for s in holder.get_children():
		(s as Polygon2D).position.x = 1280.0 - 420.0


func _on_road_challenge_pressed() -> void:
	GameMode.game_mode = "Road Challenge"
	Cars.selected_class = ""   
	Cars.selected_car_name = ""
	Cars.manual_class_clear = true
	Modes.mode = "Normal Race"
	get_tree().change_scene_to_file("res://Scenes/car_select.tscn")

func _on_free_race_pressed() -> void:
	GameMode.game_mode = "Free Race"
	Cars.selected_class = ""   
	Cars.selected_car_name = ""
	Cars.manual_class_clear = true
	get_tree().change_scene_to_file("res://Scenes/mode_select.tscn")

func _on_club_cups_pressed() -> void:
	GameMode.game_mode = "Club Cups"
	get_tree().change_scene_to_file("res://Scenes/career.tscn")

func _on_multi_device_pressed() -> void:
	GameMode.game_mode = "Multi-Device"
	$LANUI.show()
	$Control.hide()

func _on_language_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/language_menu.tscn")

func _on_vol_down_pressed() -> void:
	volume = clamp(volume - 5, 0, 100)
	update_volume_label()
	apply_volume()
	save_settings()              # Save whenever volume changes

func _on_vol_up_pressed() -> void:
	volume = clamp(volume + 5, 0, 100)
	update_volume_label()
	apply_volume()
	save_settings()              # Save whenever volume changes

func update_volume_label():
	if volume_label == null:
		volume_label = get_node_or_null("Control/VolumeLabel")
	volume_label.text = "%s: %d%%" % [
		Localization.translate("volume"),
		volume
	]
	
func apply_volume():
	var linear := float(volume) / 100.0
	AudioServer.set_bus_volume_db(0, linear_to_db(linear))

# --- SAVE & LOAD FUNCTIONS ---

func save_settings():
	var config = ConfigFile.new()
	config.set_value("audio", "volume", volume)
	config.save(SETTINGS_FILE)

func load_settings():
	var config = ConfigFile.new()
	var err = config.load(SETTINGS_FILE)
	if err == OK:
		# If the file exists, grab the volume; defaults to 40 if missing
		volume = config.get_value("audio", "volume", 40)
