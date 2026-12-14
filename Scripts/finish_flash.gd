extends CanvasLayer

const HudStyle = preload("res://Scripts/hud_style.gd")

@onready var label := $Control/Label

func _ready() -> void:
	# Big centred finish word in the game's display font.
	HudStyle.fill_screen($Control)
	HudStyle.style_label(label, 120, HudStyle.ACCENT, 14)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	HudStyle.place(label, 0.5, 0.5, 900, 180, 0, 0)
	label.pivot_offset = Vector2(450, 90)
	label.text = "FINISH"

func flash():
	label.visible = true
	label.modulate = Color(1, 1, 1, 1)
	label.scale = Vector2.ONE

	# Animation: fade + scale pop
	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(label, "scale", Vector2(1.4, 1.4), 0.25).set_trans(Tween.TRANS_BACK)
	# Hold the word on screen briefly, then fade.
	tween.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.7)

	tween.set_parallel(false)
	tween.tween_callback(Callable(self, "_hide"))

func _hide():
	label.visible = false
