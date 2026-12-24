extends CanvasLayer

const HudStyle = preload("res://UI/hud_style.gd")

@onready var timer_label := $Control/TimerLabel
@onready var pos_label := $Control/PositionLabel

var danger_label: Label

func _ready() -> void:
	# Same top-left layout as the normal race HUD.
	HudStyle.fill_screen($Control)
	HudStyle.add_panel($Control, 0.0, 0.0, 300, 122)
	HudStyle.style_label(pos_label, 60, HudStyle.TEXT, 4)
	pos_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	HudStyle.place(pos_label, 0.0, 0.0, 260, 126, 48, -3)
	HudStyle.style_label(timer_label, 22, HudStyle.MUTED, 4)
	HudStyle.place(timer_label, 0.0, 0.0, 264, 46, 48, 90)

	# "You're last" warning, top centre, shown in the final seconds before a cut.
	danger_label = Label.new()
	$Control.add_child(danger_label)
	HudStyle.style_label(danger_label, 36, HudStyle.DANGER, 10)
	danger_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HudStyle.place(danger_label, 0.5, 0.0, 640, 48, 0, 96)
	danger_label.visible = false

# ============================
# ELIMINATION HUD
# ============================

func update_elimination_timer(time_left: float) -> void:
	timer_label.text = "%s %d" % [Localization.translate("elimination_in"), int(ceil(time_left))]

func update_position(pos: int, total: int) -> void:
	pos_label.text = "%s/%d" % [HudStyle.ordinal(pos), total]

# Called every frame by EliminationManager.
func update_danger(player_is_last: bool, time_left: float) -> void:
	var show := player_is_last and time_left <= 5.0
	danger_label.visible = show
	if show:
		danger_label.text = Localization.translate("last_place_warning")
		# Pulse so it reads as urgent.
		danger_label.modulate.a = 0.55 + 0.45 * absf(sin(Time.get_ticks_msec() * 0.008))
	pos_label.add_theme_color_override("font_color", HudStyle.DANGER if player_is_last else HudStyle.TEXT)

func show_finish_flash() -> void:
	if has_node("FinishFlash"):
		$FinishFlash.flash()
