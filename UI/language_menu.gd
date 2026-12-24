extends CanvasLayer

const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")

const LANGUAGES := {
	"en": "English",
	"fr": "Français",
	"de": "Deutsch",
	"ru": "Русский",
	"sh": "Srpskohrvatski",
	"tr": "Türkçe",
	"es": "Español",
	"ar": "العربية",
	"sw": "Kiswahili",
}

func _ready() -> void:
	var root := Kit.screen(self, Kit.tr_key("language_options"), _go_back)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	root.add_child(grid)
	HudStyle.place(grid, 0.0, 0.0, 1184, 400, Kit.MARGIN, 130)
	for code: String in LANGUAGES:
		var b := Kit.button(LANGUAGES[code], _pick.bind(code), 28)
		b.name = code
		b.custom_minimum_size = Vector2(384, 110)
		grid.add_child(b)
		if code == Localization.LANG:
			Kit.mark_selected(b, true)
			b.grab_focus()

func _pick(code: String) -> void:
	Localization.set_language(code)
	Localization.refresh_ui()
	_go_back()

func _go_back() -> void:
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")
