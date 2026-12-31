extends Node3D
## The cabin the interior camera sits in: hands on the wheel, live dials, a gear lever that
## goes through the gate. Built by tools/car_generator/interiors.py, loaded by Cars/camera.gd.

## The car's outside parts without window glass, simple seats and driver.
@export var open_details: ArrayMesh
## Open cars only: the body without its roll hoops, which would stand in the way.
@export var open_shell: ArrayMesh
@export var unit := 0.36                   # one real metre in this car
@export var wheel_radius := 0.065
@export var driver := Vector3.ZERO         # the driver's eyes
@export var seats := 2                     # as many as the real car has
@export var knob_height := 0.0             # 0 = no manual gear lever

const WHEEL_TURN := 1.6                    # rad at full lock
const GRIP := deg_to_rad(14.0)             # hands sit just above the middle of the wheel
const WRIST := Vector3(0.058, -0.050, 0.066)
const ELBOW := Vector3(0.19, -0.50, -0.04)
const DIAL_START := deg_to_rad(225.0)
const DIAL_SWEEP := deg_to_rad(270.0)
const DIAL_TOP_KMH := 360.0
const CABIN_LAYER := 1 << 19               # the cabin lamp lights nothing but the cabin
# --- Changing gear ---
const REACH_TIME := 0.13                   # s from the wheel to the lever, and back
const GATE_TIME := 0.05                    # s for each leg through the gate
const REST_TIME := 0.18                    # s the hand stays on the lever afterwards
const LEAN_ALONG := 0.24                   # rad the lever leans into a gear
const LEAN_ACROSS := 0.16

var car: Node3D
var _details: MeshInstance3D
var _outside_details: Mesh
var _shell: MeshInstance3D
var _outside_shell: Mesh
var _rest := {}
var _needles: Array = []                   # [node, what it shows, value shown]
var _temperature := 0.12
var _reach := 0.0                          # 0 = both hands on the wheel, 1 = one on the lever
var _linger := 0.0
var _lever_at := Vector2.ZERO              # across and along the gate
var _gear := 1
var _leds: Array = []
var _figures: Array = []

@onready var _wheel: Node3D = $Wheel
@onready var _lever: Node3D = get_node_or_null("Lever")


func _ready() -> void:
	visible = false
	_details = get_parent().get_node_or_null("Details")
	if _details:
		_outside_details = _details.mesh
	_shell = get_parent().get_node_or_null("Body/Shell")
	if _shell:
		_outside_shell = _shell.mesh
	_rest[_wheel] = _wheel.basis
	for child in get_children():
		if child.name.begins_with("Needle_"):
			_rest[child] = child.basis
			_needles.append([child, child.name.get_slice("_", 1), 0.0])
	if has_node("Display"):
		_build_display($Display)
	for child in find_children("*", "VisualInstance3D", true, false):
		child.layers |= CABIN_LAYER
	# Keeps the dash readable on the night tracks.
	var lamp := OmniLight3D.new()
	lamp.light_cull_mask = CABIN_LAYER
	lamp.light_energy = 0.35
	lamp.light_specular = 0.0
	lamp.omni_range = 1.2
	add_child(lamp)
	lamp.position = $EyeBack.position
	if car is CarController:
		_gear = _gear_now()
		_lever_at = _slot(_gear)
	_pose(0.0)


func set_shown(on: bool) -> void:
	visible = on
	if _details and open_details:
		_details.mesh = open_details if on else _outside_details
	if _shell and open_shell:
		_shell.mesh = open_shell if on else _outside_shell


func eye(looking_back: bool) -> Transform3D:
	return ($EyeBack if looking_back else $Eye).global_transform


func _process(delta: float) -> void:
	if not visible or not (car is CarController):
		return
	var c := car as CarController
	_wheel.basis = _rest[_wheel] * Basis(Vector3(0, 0, 1), c.steering * WHEEL_TURN)
	_move_needles(c, delta)
	if _lever:
		_change_gear(delta)
	_pose(delta)


# ---------------------------------------------------------------- dials

func _move_needles(c: CarController, delta: float) -> void:
	var revs := clampf(c.rpm / c.max_rpm, 0.0, 1.0)
	_temperature = move_toward(_temperature, 0.48 + 0.12 * revs, delta * 0.02)
	for needle in _needles:
		var value := 0.0
		match needle[1]:
			"speed": value = c.current_speed / DIAL_TOP_KMH
			"tach": value = revs
			"fuel": value = 0.92 - fmod(c.distance_travelled / 60000.0, 0.8)
			"temp": value = _temperature
			"oil": value = 0.18 + 0.55 * revs
			"volt": value = 0.52 + 0.10 * minf(revs * 3.0, 1.0)
		needle[2] = lerpf(needle[2], clampf(value, 0.0, 1.0), 1.0 - exp(-delta * 14.0))
		(needle[0] as Node3D).basis = _rest[needle[0]] * Basis(Vector3(0, 0, 1), DIAL_START - DIAL_SWEEP * float(needle[2]))
	for i in _leds.size():
		(_leds[i] as Node3D).visible = revs > 0.45 + 0.052 * i
	if not _figures.is_empty():
		_figures[0].text = "%d" % roundi(SpeedSettings.convert_speed(c.current_speed))
		_figures[1].text = "R" if c.reversing else str(c.current_gear)


## Shift lights, speed and gear for the car with a screen instead of dials.
func _build_display(at: Node3D) -> void:
	for i in 10:
		var led := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.013, 0.009, 0.002) * unit
		var glow := StandardMaterial3D.new()
		glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		glow.albedo_color = Color("2fbf4a") if i < 5 else (Color("e8b21a") if i < 8 else Color("d02a22"))
		box.material = glow
		led.mesh = box
		led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		at.add_child(led)
		led.position = Vector3((i - 4.5) * 0.019, 0.031, 0.0) * unit
		_leds.append(led)
	for place in [Vector3(-0.045, -0.006, 0.001), Vector3(0.055, -0.006, 0.001)]:
		var figure := Label3D.new()
		figure.font_size = 64
		figure.pixel_size = 0.0007 * unit
		figure.modulate = Color("cfe6ff")
		figure.outline_size = 0
		at.add_child(figure)
		figure.position = place * unit
		_figures.append(figure)


# ---------------------------------------------------------------- gear lever

func _gear_now() -> int:
	var c := car as CarController
	return 0 if c.reversing else clampi(c.current_gear, 1, c.gear_count)


## Where a gear sits in an H gate: 1 top left, 2 below it, and so on; reverse (0) bottom right.
func _slot(gear: int) -> Vector2:
	var columns := ceili((car as CarController).gear_count / 2.0)
	var middle := (columns - 1) / 2.0
	if gear == 0:
		return Vector2(columns - middle, 1.0) if (car as CarController).gear_count % 2 == 0 else Vector2(columns - 1 - middle, 1.0)
	return Vector2(floori((gear - 1) / 2.0) - middle, -1.0 if gear % 2 == 1 else 1.0)


func _change_gear(delta: float) -> void:
	var target := _slot(_gear)
	var in_gear := _lever_at.is_equal_approx(target)
	# Only when you change gear yourself: in automatic both hands stay on the wheel.
	if in_gear and (car as CarController).mechanical and _gear_now() != _gear:
		_gear = _gear_now()
		target = _slot(_gear)
		in_gear = false
	if not in_gear:
		_linger = REST_TIME
	else:
		_linger -= delta
	_reach = move_toward(_reach, 1.0 if _linger > 0.0 else 0.0, delta / REACH_TIME)
	if _reach >= 1.0 and not in_gear:
		# Out of gear, across, and into the next one.
		var step := delta / GATE_TIME
		if not is_equal_approx(_lever_at.x, target.x):
			if absf(_lever_at.y) > 0.001:
				_lever_at.y = move_toward(_lever_at.y, 0.0, step)
			else:
				_lever_at.x = move_toward(_lever_at.x, target.x, step)
		else:
			_lever_at.y = move_toward(_lever_at.y, target.y, step)


# ---------------------------------------------------------------- hands

func _pose(_delta: float) -> void:
	if _lever:
		_lever.basis = Basis(Vector3(0, 0, 1), -_lever_at.x * LEAN_ACROSS) * Basis(Vector3(1, 0, 0), _lever_at.y * LEAN_ALONG)
	var inner := 1.0 if driver.x < 0.0 else -1.0           # the hand next to the gear lever
	for side: float in [1.0, -1.0]:
		var turn := Basis(Vector3(0, 0, 1), GRIP * side)
		var held := _wheel.transform * Transform3D(turn, turn * Vector3(wheel_radius * side, 0, 0))
		var elbow := driver + ELBOW * Vector3(side, 1, 1) * unit
		if _lever and side == inner and _reach > 0.0:
			var on_lever := _lever.transform * Transform3D(Basis(Vector3(0, 1, 0), deg_to_rad(-70.0) * side), Vector3(0, knob_height - 0.012 * unit, 0))
			var way := smoothstep(0.0, 1.0, _reach)
			held = held.interpolate_with(on_lever, way)
			held.origin.y += sin(way * PI) * 0.04 * unit       # lifts off the wheel, not through it
		var hand: Node3D = $HandR if side > 0.0 else $HandL
		var arm: Node3D = $ArmR if side > 0.0 else $ArmL
		hand.transform = Transform3D(held.basis.orthonormalized().scaled(Vector3.ONE * unit), held.origin)
		var wrist := hand.transform * (WRIST * Vector3(side, 1, 1))
		var along := elbow - wrist
		var z := along.normalized()
		var x := Vector3.UP.cross(z).normalized()
		arm.transform = Transform3D(Basis(x * unit, z.cross(x) * unit, along), wrist)
