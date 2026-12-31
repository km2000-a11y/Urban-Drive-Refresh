extends CanvasLayer
# Bottom-right speed cluster: big speed number, gear, an RPM bar and five
# nitro bottles. Pinned to the corner so it holds on any screen shape.
# (Speed, gear and RPM used to be 16 px text, and the nitro row was drawn
# partly below the bottom edge of the screen.)

const HudStyle = preload("res://UI/hud_style.gd")

const CLUSTER_W := 300.0
const NITRO_SLOTS := 5

var target_car: CarController

@onready var speed_label: Label = $Control/Speed
@onready var gear_label: Label = $Control/Gear
@onready var tach_label: Label = $Control/Tachometer
@onready var nitro_text: RichTextLabel = $Control/Nitro

var unit_label: Label
var rpm_bar: ProgressBar
var nitro_cells: Array[Panel] = []
var nitro_on_style: StyleBoxFlat
var nitro_off_style: StyleBoxFlat


func _ready() -> void:
	HudStyle.fill_screen($Control)
	HudStyle.add_panel($Control, 1.0, 1.0, CLUSTER_W + 36, 152, 10, 10)

	# Speed: the biggest number on screen.
	HudStyle.style_label(speed_label, 76, HudStyle.TEXT, 10)
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	speed_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	HudStyle.place(speed_label, 1.0, 1.0, CLUSTER_W - 70, 160, HudStyle.SAFE_MARGIN + 70, 34)

	unit_label = Label.new()
	$Control.add_child(unit_label)
	HudStyle.style_label(unit_label, 22, HudStyle.MUTED, 6)
	HudStyle.place(unit_label, 1.0, 1.0, 64, 30, HudStyle.SAFE_MARGIN, 24 + 74)

	# Gear: boxed, next to the unit.
	HudStyle.style_label(gear_label, 30, HudStyle.ACCENT, 8)
	gear_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HudStyle.place(gear_label, 1.0, 1.0, 64, 40, HudStyle.SAFE_MARGIN, 24 + 104)

	# RPM: a bar instead of a number.
	tach_label.visible = false
	rpm_bar = ProgressBar.new()
	rpm_bar.show_percentage = false
	rpm_bar.min_value = 0.0
	rpm_bar.max_value = 1.0
	rpm_bar.step = 0.001
	rpm_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Control.add_child(rpm_bar)
	HudStyle.place(rpm_bar, 1.0, 1.0, CLUSTER_W, 10, HudStyle.SAFE_MARGIN, 24 + 40)

	# Nitro: five bottle segments instead of text blocks.
	nitro_text.visible = false
	nitro_on_style = StyleBoxFlat.new()
	nitro_on_style.bg_color = Color("#2FA8FF")
	nitro_on_style.set_corner_radius_all(4)
	nitro_off_style = StyleBoxFlat.new()
	nitro_off_style.bg_color = Color(1, 1, 1, 0.10)
	nitro_off_style.border_color = Color(1, 1, 1, 0.25)
	nitro_off_style.set_border_width_all(1)
	nitro_off_style.set_corner_radius_all(4)

	var gap := 6.0
	var cell_w := (CLUSTER_W - gap * (NITRO_SLOTS - 1)) / NITRO_SLOTS
	for i in range(NITRO_SLOTS):
		var cell := Panel.new()
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$Control.add_child(cell)
		var from_right := HudStyle.SAFE_MARGIN + (NITRO_SLOTS - 1 - i) * (cell_w + gap)
		HudStyle.place(cell, 1.0, 1.0, cell_w, 18, from_right, 24)
		nitro_cells.append(cell)


func _process(_delta: float) -> void:
	speed_label.text = "%d" % int(round(Global.speed))
	unit_label.text = Global.speed_unit

	if Global.gear == -1:
		gear_label.text = "R"
	else:
		gear_label.text = ("M%d" if Global.mechanical else "%d") % Global.gear

	# RPM bar, turning red near the limiter.
	var max_rpm := 7000.0
	if is_instance_valid(target_car):
		max_rpm = target_car.max_rpm
	var ratio := clampf(float(Global.tachometer) / maxf(max_rpm, 1.0), 0.0, 1.0)
	rpm_bar.value = ratio
	rpm_bar.modulate = HudStyle.DANGER if ratio > 0.9 else Color.WHITE

	# Nitro bottles; the one being burned blinks in its last second.
	var blink_off := int(Time.get_ticks_msec() / 150) % 2 == 1
	for i in range(nitro_cells.size()):
		var filled := i < Global.nitro_bottles
		var burning := Global.nitro_active and i == Global.nitro_bottles - 1
		var show_on := filled and not (burning and Global.nitro_timer < 1.0 and blink_off)
		nitro_cells[i].add_theme_stylebox_override("panel", nitro_on_style if show_on else nitro_off_style)
