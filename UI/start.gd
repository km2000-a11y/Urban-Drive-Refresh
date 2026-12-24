extends CanvasLayer

signal countdown_finished

@onready var label := $Control/CountdownLabel
@onready var player := $AudioStreamPlayer

const THREE_SOUND = preload("res://Audio/SFX/three.mp3")
const TWO_SOUND = preload("res://Audio/SFX/two.mp3")
const ONE_SOUND = preload("res://Audio/SFX/one.mp3")
const GO_SOUND = preload("res://Audio/SFX/go.mp3")
const HudStyle = preload("res://UI/hud_style.gd")

func _ready() -> void:
	HudStyle.fill_screen($Control)
	HudStyle.style_label(label, 150, HudStyle.ACCENT, 14)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HudStyle.place(label, 0.5, 0.0, 600, 300, 0, 10)

func start_countdown(car_list):

	MusicManager.start_countdown()

	# Freeze cars
	for c in car_list:
		if c is CarController:
			c.controls_enabled = false
			c.velocity = Vector3.ZERO

	var cam = get_viewport().get_camera_3d()

	visible = true

	if cam and cam.has_method("set_countdown_view"):
		cam.set_countdown_view(0)

	player.stream = THREE_SOUND
	player.play()

	label.text = "3"
	await get_tree().create_timer(1.0).timeout

	if cam and cam.has_method("set_countdown_view"):
		cam.set_countdown_view(1)

	player.stream = TWO_SOUND
	player.play()

	label.text = "2"
	await get_tree().create_timer(1.0).timeout

	if cam and cam.has_method("set_countdown_view"):
		cam.set_countdown_view(2)

	player.stream = ONE_SOUND
	player.play()

	label.text = "1"
	await get_tree().create_timer(1.0).timeout

	if cam and cam.has_method("end_countdown_view"):
		cam.end_countdown_view()

	player.stream = GO_SOUND
	player.play()

	label.text = "GO!"
	await get_tree().create_timer(0.7).timeout

	# Unfreeze cars
	for c in car_list:
		if c is CarController:
			c.controls_enabled = true
			c.hard_frozen = false

	visible = false

	get_parent().race_started = true
	countdown_finished.emit()
