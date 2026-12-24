extends CanvasLayer
# Free Race and LAN: pick a mode. Career races have theirs fixed (ClubCups.EVENTS).

const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")

const MODES := {
	"NormalRaceBtn": "Normal Race",
	"DuelBtn": "Duel",
	"EliminationBtn": "Elimination",
	"RadarRaceBtn": "Radar Race",
	"CopChaseBtn": "Cop Chase",
}

func _ready() -> void:
	MusicManager.play_menu_music()
	var root := Kit.screen(self, Kit.tr_key("select_mode"), _on_back_btn_pressed)
	var list := Kit.vbox(12)
	root.add_child(list)
	HudStyle.place(list, 0.0, 0.0, 1184, 500, Kit.MARGIN, 116)
	for id in MODES:
		var mode: String = MODES[id]
		var b := Kit.button("", _pick.bind(mode))
		b.name = id
		b.custom_minimum_size.y = 88
		var text := Kit.vbox(-10)
		text.alignment = BoxContainer.ALIGNMENT_CENTER
		text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(text)
		text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		text.offset_left = 28
		text.offset_right = -20
		text.add_child(Kit.label(Kit.mode_name(mode), 28, HudStyle.TEXT, true))
		text.add_child(Kit.label(Kit.tr_key("about_" + mode.to_lower().replace(" ", "_")), 17, HudStyle.MUTED))
		list.add_child(b)
	(list.get_child(0) as Button).grab_focus()

func _pick(mode: String) -> void:
	Modes.mode = mode
	Cars.dealership_mode = false
	get_tree().change_scene_to_file("res://UI/car_select.tscn")

func _on_back_btn_pressed() -> void:
	ChampionshipState.reset()
	GameMode.game_mode = ""
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")
