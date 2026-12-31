extends Node3D
## The cabin the interior camera sits in: turns the steering wheel, moves the needles.
## Built by tools/car_generator/interiors.py, loaded by Cars/camera.gd when the player picks the view.

## The car's outside parts without window glass, simple seats and driver.
@export var open_details: ArrayMesh
## Open cars only: the body without its roll hoops, which would stand in the way.
@export var open_shell: ArrayMesh

const WHEEL_TURN := 2.0                    # rad at full lock
const DIAL_START := deg_to_rad(225.0)
const DIAL_SWEEP := deg_to_rad(270.0)
const DIAL_TOP_KMH := 360.0
const CABIN_LAYER := 1 << 19               # the cabin lamp lights nothing but the cabin

var car: Node3D
var _details: MeshInstance3D
var _outside_details: Mesh
var _shell: MeshInstance3D
var _outside_shell: Mesh
var _rest := {}

@onready var _wheel: Node3D = $Wheel
@onready var _tach: Node3D = get_node_or_null("Tach")
@onready var _speed: Node3D = get_node_or_null("Speed")


func _ready() -> void:
	visible = false
	_details = get_parent().get_node_or_null("Details")
	if _details:
		_outside_details = _details.mesh
	_shell = get_parent().get_node_or_null("Body/Shell")
	if _shell:
		_outside_shell = _shell.mesh
	for part in [_wheel, _tach, _speed]:
		if part:
			_rest[part] = part.basis
	for child in get_children():
		if child is MeshInstance3D:
			child.layers |= CABIN_LAYER
	# Keeps the dash readable on the night tracks.
	var lamp := OmniLight3D.new()
	lamp.light_cull_mask = CABIN_LAYER
	lamp.light_energy = 0.35
	lamp.light_specular = 0.0
	lamp.omni_range = 1.2
	add_child(lamp)
	lamp.position = $EyeBack.position


func set_shown(on: bool) -> void:
	visible = on
	if _details and open_details:
		_details.mesh = open_details if on else _outside_details
	if _shell and open_shell:
		_shell.mesh = open_shell if on else _outside_shell


func eye(looking_back: bool) -> Transform3D:
	return ($EyeBack if looking_back else $Eye).global_transform


func _process(_delta: float) -> void:
	if not visible or not (car is CarController):
		return
	var c := car as CarController
	_turn(_wheel, c.steering * WHEEL_TURN)
	_turn(_tach, DIAL_START - DIAL_SWEEP * clampf(c.rpm / c.max_rpm, 0.0, 1.0))
	_turn(_speed, DIAL_START - DIAL_SWEEP * clampf(c.current_speed / DIAL_TOP_KMH, 0.0, 1.0))


func _turn(part: Node3D, angle: float) -> void:
	if part:
		part.basis = _rest[part] * Basis(Vector3(0, 0, 1), angle)
