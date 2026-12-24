extends RefCounted
# Shared look for in-race UI: fonts, colours and anchored placement.
# Use with: const HudStyle = preload("res://UI/hud_style.gd")

const ACCENT := Color("#FF5A1F")      # Urban Drive orange-red (from the cover)
const TEXT := Color("#F4F5F7")
const MUTED := Color("#AEB4BF")
const WARNING := Color("#FFC233")
const DANGER := Color("#FF3B3B")
const PANEL := Color(0.06, 0.07, 0.09, 0.72)
const SAFE_MARGIN := 24.0

const DISPLAY_FONT_PATH := "res://Fonts/Noto_Sans/static/NotoSans_Condensed-Bold.ttf"


static func display_font() -> Font:
	# UiTheme builds the font once (with the Arabic fallback); reuse it if present.
	var tree := Engine.get_main_loop() as SceneTree
	if tree:
		var ui_theme := tree.root.get_node_or_null("UiTheme")
		if ui_theme and ui_theme.get("display_font") != null:
			return ui_theme.display_font
	var f := load(DISPLAY_FONT_PATH) as Font
	return f if f else ThemeDB.fallback_font


# Big, bold, outlined text that stays readable over the 3D scene.
static func style_label(label: Label, size: int, color: Color = TEXT, outline: int = 8) -> void:
	label.add_theme_font_override("font", display_font())
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("outline_size", outline)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE


# Make a HUD root Control cover the whole screen and ignore the mouse.
static func fill_screen(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE


# Pin a control to a corner/edge of its full-screen parent.
# ax / ay: 0 = left/top, 0.5 = centre, 1 = right/bottom.
# mx / my: distance from that edge (ignored on a centred axis).
static func place(c: Control, ax: float, ay: float, w: float, h: float,
		mx: float = SAFE_MARGIN, my: float = SAFE_MARGIN) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay

	var left := mx
	if ax >= 1.0:
		left = -w - mx
	elif ax > 0.0:
		left = -w / 2.0

	var top := my
	if ay >= 1.0:
		top = -h - my
	elif ay > 0.0:
		top = -h / 2.0

	c.offset_left = left
	c.offset_top = top
	c.offset_right = left + w
	c.offset_bottom = top + h


# Dark panel with the accent bar down its left edge, as on the menu cards.
static func panel_box(accent := ACCENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = PANEL
	s.border_color = accent
	s.border_width_left = 5
	s.set_corner_radius_all(4)
	s.content_margin_left = 18
	s.content_margin_right = 14
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

# A panel behind HUD text, placed like place().
static func add_panel(root: Control, ax: float, ay: float, w: float, h: float,
		mx: float = SAFE_MARGIN, my: float = SAFE_MARGIN) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", panel_box())
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	root.move_child(p, 0)
	place(p, ax, ay, w, h, mx, my)
	return p


static func ordinal(pos: int) -> String:
	var suffix := "th"
	if pos == 1:
		suffix = "st"
	elif pos == 2:
		suffix = "nd"
	elif pos == 3:
		suffix = "rd"
	return "%d%s" % [pos, suffix]
