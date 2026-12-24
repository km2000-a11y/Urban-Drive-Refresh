extends CanvasLayer

const HudStyle = preload("res://UI/hud_style.gd")

@onready var stopwatch_label := $Control/StopwatchLabel
@onready var lap_label := $Control/LapLabel
@onready var pos_label := $Control/PositionLabel
@onready var radar_target := $Control/RadarTargetLabel

var info_panel: Panel

func _ready() -> void:
	_layout()

# ============================
# LAYOUT
# Race info is pinned to the top-left corner inside a 24 px safe margin,
# so it no longer overlaps (position and timer used to collide) and it
# holds on any screen shape. Speed lives bottom-right (speedometer.gd).
# ============================
func _layout() -> void:
	HudStyle.fill_screen($Control)

	info_panel = HudStyle.add_panel($Control, 0.0, 0.0, 220, 152)
	HudStyle.style_label(pos_label, 60, HudStyle.TEXT, 4)
	pos_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	HudStyle.place(pos_label, 0.0, 0.0, 190, 126, 48, -3)
	HudStyle.style_label(lap_label, 22, HudStyle.TEXT, 4)
	HudStyle.place(lap_label, 0.0, 0.0, 190, 46, 48, 88)
	HudStyle.style_label(stopwatch_label, 22, HudStyle.MUTED, 4)
	HudStyle.place(stopwatch_label, 0.0, 0.0, 190, 46, 48, 119)
	# Radar Race target: top centre, where the eye is.
	HudStyle.style_label(radar_target, 28, HudStyle.WARNING, 4)
	radar_target.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	radar_target.add_theme_stylebox_override("normal", HudStyle.panel_box(HudStyle.WARNING))
	HudStyle.place(radar_target, 0.5, 0.0, 380, 56, 0, 24)

# ============================
# NORMAL RACE HUD
# ============================

func update_stopwatch(ms: int) -> void:
	var minutes = ms / 60000
	var seconds = (ms % 60000) / 1000.0
	stopwatch_label.text = "%02d:%05.2f" % [minutes, seconds]

func update_lap(current: int, total: int) -> void:
	var laps_key := Localization.translate("laps")
	lap_label.text = "%s %d/%d" % [laps_key.to_upper(), current, total]

func update_position(pos: int, total: int) -> void:
	pos_label.text = "%s/%d" % [HudStyle.ordinal(pos), total]

# ============================
# SPEED FORMATTER
# ============================

func format_speed(speed_kmh: float) -> String:
	var use_mph := SpeedSettings.SPEED_UNIT == "mph"

	if use_mph:
		var mph := speed_kmh * 0.621371
		return "%d mph" % mph
	else:
		return "%d km/h" % speed_kmh

# ============================
# RADAR TARGET UPDATE
# ============================

func update_radar_target(speed_kmh: float) -> void:
	var formatted := format_speed(speed_kmh)
	radar_target.text = formatted
