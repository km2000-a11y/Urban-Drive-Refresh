extends CanvasLayer

const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")
const TrackMap = preload("res://UI/track_map.gd")

func _ready() -> void:
	var root := Kit.screen(self, Kit.tr_key("select_track"), _on_back_btn_pressed)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	root.add_child(grid)
	HudStyle.place(grid, 0.0, 0.0, 1184, 530, Kit.MARGIN, 108)
	for id: String in TrackRegistry.tracks:
		var b := Kit.button("", _start_race_with_track.bind(id))
		b.name = id
		b.custom_minimum_size = Vector2(225, 254)
		grid.add_child(b)
		var map := Kit.track_map(id, 150)
		b.add_child(map)
		HudStyle.place(map, 0.5, 0.0, 150, 150, 0, 16)
		var title := Kit.label(TrackMap.display_name(id), 22, HudStyle.TEXT, true)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_child(title)
		HudStyle.place(title, 0.5, 1.0, 205, 30, 0, 38)
		var length := Kit.label(TrackMap.length_text(id), 16, HudStyle.MUTED)
		length.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_child(length)
		HudStyle.place(length, 0.5, 1.0, 205, 24, 0, 12)
	(grid.get_child(0) as Button).grab_focus()

func _start_race_with_track(track_name: String) -> void:
	RoadChallengeState.active_track = track_name

	if GameMode.game_mode == "Multi-Device":
		var my_color: Color = Cars.selected_color

		# Сообщаем всем игрокам выбранный цвет.
		LanManager.rpc(
			"sync_my_color",
			my_color.r,
			my_color.g,
			my_color.b
		)

		# Трассу запускает только хост.
		if multiplayer.is_server():
			LanManager.rpc("sync_track_and_start", track_name)
	else:
		TrackName.track_name = track_name
		get_tree().change_scene_to_file("res://Race/main.tscn")

func _on_back_btn_pressed() -> void:
	if Modes.mode == "Cop Chase":
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")
	else:
		get_tree().change_scene_to_file("res://UI/car_select.tscn")
