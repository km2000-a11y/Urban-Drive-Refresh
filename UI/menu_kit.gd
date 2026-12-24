extends RefCounted
# Shared look for every menu: dark background, big title, accent bar buttons, cards.
# Use with: const Kit = preload("res://UI/menu_kit.gd")

const HudStyle = preload("res://UI/hud_style.gd")
const TrackMap = preload("res://UI/track_map.gd")

const BG := Color("#0E1014")
const CARD := Color("#1A1D24")
const CARD_HOVER := Color("#232733")
const BORDER := Color("#2E333D")
const GOLD := Color("#FFC233")
const MARGIN := 48.0

static func tr_key(key: String) -> String:
	return Localization.translate(key)

# $1234567 -> $1,234,567
static func money(amount: int) -> String:
	var digits := str(absi(amount))
	var out := ""
	while digits.length() > 3:
		out = "," + digits.right(3) + out
		digits = digits.left(-3)
	return ("-$" if amount < 0 else "$") + digits + out

# Background, title and Back button. Returns the full-screen root to add content to.
static func screen(owner: Node, title: String, on_back := Callable()) -> Control:
	var root := Control.new()
	root.name = "Screen"
	owner.add_child(root)
	owner.move_child(root, 0)
	HudStyle.fill_screen(root)
	add_background(root)
	add_title(root, title)
	if on_back.is_valid():
		var back := button(tr_key("back"), on_back, 20)
		back.name = "BackBtn"
		root.add_child(back)
		HudStyle.place(back, 0.0, 1.0, 200, 46, MARGIN, 24)
	return root

static func add_background(root: Control) -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	root.move_child(bg, 0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := Polygon2D.new()   # quiet slanted band behind the header
	shade.polygon = PackedVector2Array([Vector2(0, 0), Vector2(4000, 0), Vector2(4000, 84), Vector2(0, 84)])
	shade.color = Color(1, 1, 1, 0.025)
	bg.add_child(shade)
	for i in 3:
		var stripe := Polygon2D.new()
		var x := 18.0 - i * 11.0
		stripe.polygon = PackedVector2Array([Vector2(x + 12, 14), Vector2(x + 19, 14), Vector2(x + 7, 70), Vector2(x, 70)])
		stripe.color = Color(HudStyle.ACCENT, 1.0 - i * 0.35)
		bg.add_child(stripe)

# (The label is taller than the header: the Arabic fallback font has tall lines.)
static func add_title(root: Control, title: String) -> Label:
	var l := label(title, 44, HudStyle.TEXT, true)
	l.name = "Title"
	root.add_child(l)
	HudStyle.place(l, 0.0, 0.0, 800, 110, MARGIN, -14)
	return l

# Current balance, top right.
static func add_balance(root: Control) -> Label:
	var l := label(tr_key("balance") + "  " + money(Cars.player_money), 26, GOLD, true)
	l.name = "Balance"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(l)
	HudStyle.place(l, 1.0, 0.0, 420, 72, MARGIN, 5)
	return l

static func label(text: String, size := 18, color := HudStyle.TEXT, display := false) -> Label:
	var l := Label.new()
	l.set_meta("no_auto_translate", true)
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if display:
		l.add_theme_font_override("font", HudStyle.display_font())
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

# A label that takes the room left in its row and shortens long text with "…".
static func stretch(l: Label) -> Label:
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return l

static func box(bg: Color, border := Color.TRANSPARENT, bar := Color.TRANSPARENT, pad := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1 if border.a > 0.0 else 0)
	if bar.a > 0.0:
		s.border_color = bar
		s.set_border_width_all(0)
		s.border_width_left = 5
	s.set_corner_radius_all(4)
	s.set_content_margin_all(pad)
	s.content_margin_top = pad * 0.6
	s.content_margin_bottom = pad * 0.6
	return s

static func style_button(b: Button, size := 22, primary := false, pad_y := 8.0) -> void:
	b.add_theme_font_size_override("font_size", size)
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var on := HudStyle.ACCENT
	b.add_theme_stylebox_override("normal", box(on.darkened(0.1) if primary else CARD, Color.TRANSPARENT if primary else BORDER))
	b.add_theme_stylebox_override("hover", box(on.lightened(0.12) if primary else CARD_HOVER, Color.TRANSPARENT, Color.WHITE if primary else on))
	b.add_theme_stylebox_override("pressed", box(on.darkened(0.3)))
	b.add_theme_stylebox_override("disabled", box(Color(CARD, 0.45), Color(BORDER, 0.5)))
	var focus := box(Color.TRANSPARENT, Color.WHITE if primary else on)
	focus.draw_center = false
	focus.set_border_width_all(2)
	b.add_theme_stylebox_override("focus", focus)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var s := b.get_theme_stylebox(state)
		s.content_margin_top = pad_y
		s.content_margin_bottom = pad_y

static func button(text: String, on_press: Callable, size := 22, primary := false) -> Button:
	var b := Button.new()
	b.set_meta("no_auto_translate", true)
	b.text = text
	style_button(b, size, primary)
	b.pressed.connect(on_press)
	return b

# The selected entry of a list or tab row.
static func mark_selected(b: Button, on: bool) -> void:
	var s := box(CARD_HOVER, Color.TRANSPARENT, HudStyle.ACCENT) if on else box(CARD, BORDER)
	var hover := b.get_theme_stylebox("hover")   # keep this button's own margins
	s.content_margin_top = hover.content_margin_top
	s.content_margin_bottom = hover.content_margin_bottom
	s.content_margin_right = hover.content_margin_right
	b.add_theme_stylebox_override("normal", s)

static func card(pad := 18) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(CARD, BORDER, Color.TRANSPARENT, pad))
	return p

static func vbox(gap := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v

static func hbox(gap := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	return h

static func scroll(content: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(content)
	return s

static func track_map(track: String, side: float, color := HudStyle.TEXT, width := 3.0) -> Control:
	var m := TrackMap.new()
	m.track_name = track
	m.color = color
	m.line_width = width
	m.custom_minimum_size = Vector2(side, side)
	return m

static func progress(ratio: float, color := HudStyle.ACCENT) -> ProgressBar:
	var p := ProgressBar.new()
	p.max_value = 1.0
	p.step = 0.001
	p.value = ratio
	p.show_percentage = false
	p.custom_minimum_size.y = 8
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(4)
	p.add_theme_stylebox_override("fill", fill)
	return p

# The name of a mode such as "Radar Race" in the current language.
static func mode_name(mode: String) -> String:
	return tr_key(mode.to_lower().replace(" ", "_"))

static func clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
