extends CanvasLayer

const HudStyle = preload("res://Scripts/hud_style.gd")

@onready var stopwatch_label := $Control/StopwatchLabel
@onready var lap_label := $Control/LapLabel
@onready var pos_label := $Control/PositionLabel
@onready var radar_target := $Control/RadarTargetLabel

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

	HudStyle.style_label(pos_label, 72, HudStyle.TEXT, 10)
	HudStyle.place(pos_label, 0.0, 0.0, 320, 84)

	HudStyle.style_label(lap_label, 26, HudStyle.TEXT, 6)
	HudStyle.place(lap_label, 0.0, 0.0, 320, 34, HudStyle.SAFE_MARGIN, 24 + 100)

	HudStyle.style_label(stopwatch_label, 26, HudStyle.MUTED, 6)
	HudStyle.place(stopwatch_label, 0.0, 0.0, 320, 34, HudStyle.SAFE_MARGIN, 24 + 100 + 34)

	# Radar Race target: top centre, where the eye is.
	HudStyle.style_label(radar_target, 30, HudStyle.WARNING, 8)
	radar_target.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HudStyle.place(radar_target, 0.5, 0.0, 480, 44, 0, 24)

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
