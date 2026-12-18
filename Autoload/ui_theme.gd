extends Node
# Game-wide look. Builds one Theme in code and applies it to the root window,
# so every menu gets the same fonts, buttons, focus outline and panels.
#
# Fonts: noto_sans.tres (used before) had no font data in it, so the game was
# falling back to a system font. We now load the bundled Noto Sans .ttf files
# directly, with Noto Sans Arabic as a fallback for the Arabic language option.

const ACCENT := Color("#FF5A1F")
const ACCENT_DARK := Color("#C9420F")
const TEXT := Color("#F4F5F7")
const MUTED := Color("#AEB4BF")
const BG := Color("#0E1014")
const PANEL := Color("#1A1D24")
const PANEL_HOVER := Color("#232733")
const BORDER := Color("#2E333D")

const BODY_FONT := "res://Fonts/Noto_Sans/static/NotoSans-Regular.ttf"
const BODY_BOLD_FONT := "res://Fonts/Noto_Sans/static/NotoSans-SemiBold.ttf"
const DISPLAY_FONT := "res://Fonts/Noto_Sans/static/NotoSans_Condensed-Bold.ttf"
const ARABIC_FONT := "res://Fonts/Noto_Sans_Arabic/NotoSansArabic-Regular.ttf"
const ARABIC_BOLD_FONT := "res://Fonts/Noto_Sans_Arabic/NotoSansArabic-Bold.ttf"

var global_theme: Theme
var body_font: Font
var button_font: Font
var display_font: Font


func _ready():
	body_font = _make_font(BODY_FONT, ARABIC_FONT)
	button_font = _make_font(BODY_BOLD_FONT, ARABIC_BOLD_FONT)
	display_font = _make_font(DISPLAY_FONT, ARABIC_BOLD_FONT)

	global_theme = _build_theme()
	get_tree().root.theme = global_theme


# Kept for Localization, which calls it when the language changes.
# The Arabic fallback font covers Arabic text, so nothing needs swapping.
func apply_language_font(_lang: String) -> void:
	pass


func _make_font(path: String, fallback_path: String) -> Font:
	var base := load(path) as Font
	if base == null:
		push_warning("UiTheme: could not load font " + path)
		return ThemeDB.fallback_font

	var fallback := load(fallback_path) as Font
	if fallback == null:
		return base

	var font := FontVariation.new()
	font.base_font = base
	font.fallbacks = [fallback]
	return font


func _box(bg: Color, border: Color, border_width: int, radius: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


func _build_theme() -> Theme:
	var t := Theme.new()
	t.default_font = body_font
	t.default_font_size = 20

	# --- Buttons ---
	t.set_font("font", "Button", button_font)
	t.set_stylebox("normal", "Button", _box(PANEL, BORDER, 2))
	t.set_stylebox("hover", "Button", _box(PANEL_HOVER, ACCENT, 2))
	t.set_stylebox("pressed", "Button", _box(ACCENT_DARK, ACCENT, 2))
	t.set_stylebox("disabled", "Button", _box(PANEL.darkened(0.35), BORDER.darkened(0.3), 2))

	# Visible keyboard / gamepad focus.
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = ACCENT
	focus.set_border_width_all(3)
	focus.set_corner_radius_all(8)
	focus.expand_margin_left = 3
	focus.expand_margin_right = 3
	focus.expand_margin_top = 3
	focus.expand_margin_bottom = 3
	t.set_stylebox("focus", "Button", focus)

	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_hover_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", MUTED.darkened(0.35))

	# --- Labels ---
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.8))

	# --- Panels ---
	t.set_stylebox("panel", "Panel", _box(Color(BG, 0.92), BORDER, 1, 10))
	t.set_stylebox("panel", "PanelContainer", _box(Color(BG, 0.92), BORDER, 1, 10))

	# --- Progress bars (RPM, stat bars) ---
	var pb_bg := _box(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 0, 4)
	pb_bg.content_margin_top = 0
	pb_bg.content_margin_bottom = 0
	var pb_fill := _box(ACCENT, Color(0, 0, 0, 0), 0, 4)
	pb_fill.content_margin_top = 0
	pb_fill.content_margin_bottom = 0
	t.set_stylebox("background", "ProgressBar", pb_bg)
	t.set_stylebox("fill", "ProgressBar", pb_fill)

	# --- Sliders (volume) ---
	var slider_track := _box(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), 0, 3)
	slider_track.content_margin_top = 3
	slider_track.content_margin_bottom = 3
	var slider_fill := _box(ACCENT, Color(0, 0, 0, 0), 0, 3)
	slider_fill.content_margin_top = 3
	slider_fill.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", slider_track)
	t.set_stylebox("grabber_area", "HSlider", slider_fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", slider_fill)

	return t
