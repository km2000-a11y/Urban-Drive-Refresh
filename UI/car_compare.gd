extends Control
## Full-screen table of cars: one row each, a bar for every stat, best value in gold.
## Choosing a column heading sorts by it; choosing a car sends `picked`.

signal picked(entry: Dictionary)

const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")

# entry key -> text key of the column heading
const COLUMNS := {
	"overall": "overall", "speed": "stat_speed", "acceleration": "stat_acceleration",
	"handling": "stat_handling", "braking": "stat_braking",
}
const NAME_WIDTH := 308.0
const COLUMN_WIDTH := 165.0
const ROW_HEIGHT := 50.0

var _load_cars: Callable   # (all_classes: bool) -> Array of entries, see car_select.gd
var _current := ""
var _all := false
var _sort := "overall"
var _entries := {}         # all_classes -> entries, so switching back is instant
var _rows: VBoxContainer
var _list: ScrollContainer
var _tabs := {}
var _headings := {}

func setup(load_cars: Callable, current_car: String) -> void:
	_load_cars = load_cars
	_current = current_car

func _ready() -> void:
	name = "CarCompare"
	HudStyle.fill_screen(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	Kit.add_background(self)
	Kit.add_title(self, Kit.tr_key("compare_cars"))

	var tabs := Kit.hbox(8)
	add_child(tabs)
	HudStyle.place(tabs, 1.0, 0.0, 408, 46, Kit.MARGIN, 18)
	for all in [false, true]:
		var tab := Kit.button(Kit.tr_key("all_cars" if all else "this_class"), _show.bind(all), 18)
		tab.custom_minimum_size = Vector2(200, 46)
		tabs.add_child(tab)
		_tabs[all] = tab

	var head := Kit.hbox(8)
	add_child(head)
	HudStyle.place(head, 0.0, 0.0, 1184, 38, Kit.MARGIN, 94)
	var hint := Kit.label(Kit.tr_key("compare_hint"), 15, HudStyle.MUTED)
	hint.custom_minimum_size.x = NAME_WIDTH
	hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.add_child(hint)
	for key: String in COLUMNS:
		var b := Kit.button(Kit.tr_key(COLUMNS[key]), _sort_by.bind(key), 17)
		b.custom_minimum_size = Vector2(COLUMN_WIDTH, 38)
		head.add_child(b)
		_headings[key] = b

	_rows = Kit.vbox(4)
	_list = Kit.scroll(_rows)
	add_child(_list)
	HudStyle.place(_list, 0.0, 0.0, 1200, 486, Kit.MARGIN, 142)

	var back := Kit.button(Kit.tr_key("back"), queue_free, 20)
	add_child(back)
	HudStyle.place(back, 0.0, 1.0, 200, 54, Kit.MARGIN, 24)
	_show(false)
	var here := _rows.get_node_or_null(_current.validate_node_name()) as Button
	if here:
		here.grab_focus.call_deferred()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		queue_free()

func _show(all: bool) -> void:
	_all = all
	if not _entries.has(all):
		_entries[all] = _load_cars.call(all)
	for key in _tabs:
		Kit.mark_selected(_tabs[key], key == all)
	_fill()

func _sort_by(key: String) -> void:
	_sort = key
	_fill()

func _fill() -> void:
	for key in _headings:
		Kit.mark_selected(_headings[key], key == _sort)
	Kit.clear(_rows)
	var entries: Array = _entries[_all]
	entries.sort_custom(func(a, b): return a[_sort] > b[_sort] if a[_sort] != b[_sort] else a.name < b.name)
	var best := {}
	for key in COLUMNS:
		best[key] = 0.0
		for e in entries:
			best[key] = maxf(best[key], e[key])
	for e in entries:
		var row := _row(e, best)
		_rows.add_child(row)
		if e.name == _current:
			Kit.mark_selected(row, true)
	_list.scroll_vertical = 0   # best first

func _row(e: Dictionary, best: Dictionary) -> Button:
	var row := Kit.button("", picked.emit.bind(e))
	row.name = str(e.name).validate_node_name()
	row.custom_minimum_size.y = ROW_HEIGHT
	row.mouse_filter = Control.MOUSE_FILTER_PASS   # so a finger can drag the list
	var line := Kit.hbox(8)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line)
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 14

	var names := Kit.vbox(-4)
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	names.custom_minimum_size.x = NAME_WIDTH - 14
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(names)
	names.add_child(Kit.stretch(Kit.label(e.name, 18)))
	if _all:
		names.add_child(Kit.stretch(Kit.label(e.class_label, 13, HudStyle.MUTED)))

	for key: String in COLUMNS:
		var is_best := is_equal_approx(e[key], best[key])
		var cell := Kit.vbox(2)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.custom_minimum_size.x = COLUMN_WIDTH
		cell.alignment = BoxContainer.ALIGNMENT_CENTER
		line.add_child(cell)
		cell.add_child(Kit.label(e.text[key], 17, Kit.GOLD if is_best else HudStyle.TEXT))
		var bar := Kit.progress(e[key], Kit.GOLD if is_best else HudStyle.ACCENT)
		bar.add_theme_stylebox_override("background", Kit.box(Kit.BORDER, Color.TRANSPARENT, Color.TRANSPARENT, 0))
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(bar)
	return row
