extends Camera3D

#Nice

@export var target: Node3D
@onready var forward_ref: Node3D = target.get_node("ForwardRef")

# --- Chase cam settings ---
@export var chase_distance := 6.0
@export var chase_height := 2.0
@export var smooth_speed := 10.0
@export var collision_offset := 0.2
var countdown_mode := false
var front_cam_mode := false
var countdown_stage := 0
@export var min_distance := 3.0

# --- Windshield cam (half meter in front) ---
@export var windshield_offset := Vector3(0, 1.2, -0.5)

# --- Camera mode toggle ---
enum View { CHASE, WINDSHIELD, INTERIOR }
var view := View.CHASE
var _view_outside := View.CHASE     # where I takes you back to

# --- Interior cam: sits in the car's own cabin (Models/Cars/<car>/interior.tscn) ---
const INTERIOR_FOV := 68.0
const INTERIOR_LEAN := 0.5     # how much of the body's roll the driver's head follows
const INTERIOR_NEAR := 0.02
# The dash is right in front of you, so the cabin gets its own small movements (real metres)
# instead of the outside cameras' shake.
const HEAD_PUSHED_BACK := 0.035    # nitro presses you into the seat
const HEAD_TREMBLE := 0.0006       # nitro and very high speed
const HEAD_JOLT := 0.03            # the hardest hit
var _pushed_back := 0.0
var _interior: Node3D = null
var _outside_near := -1.0

# --- Rear view toggle ---
var rear_view := false

# --- Shake ---
const NITRO_KICK := 0.045         # the moment the nitrous hits; it is gone in NITRO_KICK_TIME
const NITRO_KICK_TIME := 0.35
const NITRO_BUZZ := 0.006         # what stays while it burns
var _nitro_kick := 0.0
var _nitro_was_on := false
var shake_strength := 0.0

# --- Speed feel: FOV widens with speed, extra shake on impacts and nitro ---
@export var fov_min_extra := 0.0      # extra degrees at standstill
@export var fov_max_extra := 14.0     # extra degrees at FOV_FULL_SPEED_KMH
@export var fov_nitro_extra := 6.0
const FOV_FULL_SPEED_KMH := 260.0
# In a drift the chase camera stays this far round towards where the car is going,
# so you see it sideways and can see the road ahead (0 = glued behind the bumper).
const DRIFT_VIEW := 0.45
var base_fov := -1.0
var impact_shake := 0.0

func add_impact_shake(amount: float) -> void:
	impact_shake = maxf(impact_shake, amount)

func _update_speed_feel(delta: float, nitro_on: bool) -> void:
	if base_fov < 0.0:
		base_fov = fov
	var speed_kmh := 0.0
	if target is CarController:
		speed_kmh = (target as CarController).current_speed
	var k := clampf(speed_kmh / FOV_FULL_SPEED_KMH, 0.0, 1.0)
	var extra := lerpf(fov_min_extra, fov_max_extra, k * k)
	if nitro_on:
		extra += fov_nitro_extra
	var target_fov := base_fov + extra
	if view == View.INTERIOR:
		target_fov = INTERIOR_FOV + extra * 0.4      # the dash shouldn't stretch away
	fov = lerpf(fov, target_fov, clampf(delta * 3.0, 0.0, 1.0))
	impact_shake = move_toward(impact_shake, 0.0, delta * 1.5)


func _physics_process(delta):
	if target == null:
		return
	_show_interior(view == View.INTERIOR and current and not countdown_mode)
	if countdown_mode:
		var car_pos := target.global_transform.origin
		var forward := -target.global_transform.basis.z.normalized()
		var right := target.global_transform.basis.x.normalized()

		match countdown_stage:
			0: # Front view
				global_position = car_pos + forward * 5.0 + Vector3.UP * 1.5

			1: # Side view
				global_position = car_pos + right * 5.0 + Vector3.UP * 1.5

			2: # Rear view
				global_position = car_pos - forward * 5.0 + Vector3.UP * 1.5

		look_at(car_pos, Vector3.UP)
		return
	# ---------------------------------------------------------
	# CAMERA MODE TOGGLE
	# ---------------------------------------------------------
	# ---------------------------------------------------------
	# REAR VIEW TOGGLE
	# ---------------------------------------------------------
	if Input.is_action_just_pressed("rear_view"):
		rear_view = not rear_view
		front_cam_mode = !front_cam_mode

	# Z switches between chase and windshield, I sits you inside and back out again.
	if Input.is_action_just_pressed("change_cam"):
		view = View.WINDSHIELD if view == View.CHASE else View.CHASE
	if Input.is_action_just_pressed("interior_cam"):
		if view == View.INTERIOR:
			view = _view_outside
		elif _load_interior():
			_view_outside = view
			view = View.INTERIOR

	# ---------------------------------------------------------
	# SHAKE (smooth sinusoidal)
	# ---------------------------------------------------------
	var nitro_on: bool = target is CarController and (target as CarController).nos_flow > 0.5
	_nitro_kick = maxf(_nitro_kick - delta / NITRO_KICK_TIME, 0.0)
	if nitro_on and not _nitro_was_on:
		_nitro_kick = 1.0
		_nitro_was_on = true
	elif not nitro_on and not (target is CarController and (target as CarController).nitro_active):
		_nitro_was_on = false      # a gear change alone is no new hit

	# Base shake: nitro, plus a little at very high speed, plus impacts.
	var speed_shake := 0.0
	if target is CarController and (target as CarController).current_speed > 200.0:
		speed_shake = clampf(((target as CarController).current_speed - 200.0) / 200.0, 0.0, 1.0) * 0.03
	var wanted_shake := _nitro_kick * NITRO_KICK + (NITRO_BUZZ if nitro_on else 0.0) + speed_shake + impact_shake
	if wanted_shake > shake_strength:
		shake_strength = lerp(shake_strength, wanted_shake, delta * 6.0)
	else:
		shake_strength = lerp(shake_strength, wanted_shake, delta * 4.0)

	_update_speed_feel(delta, nitro_on)

	var t := Time.get_ticks_msec() * 0.005
	var shake_offset := Vector3(
		sin(t * 12.0) * shake_strength,
		cos(t * 15.0) * shake_strength * 0.5,
		0.0
	)

	if view == View.INTERIOR and current and _interior:
		_show_interior(true)
		_sit_inside(_head_movement(delta, nitro_on, speed_shake))
		return

	# ---------------------------------------------------------
	# CAR POSITION + DIRECTIONS
	# ---------------------------------------------------------
	var car_pos := target.global_transform.origin
	var forward := -target.global_transform.basis.z.normalized()
	var car_forward :Vector3 = (forward_ref.global_transform.origin - car_pos).normalized()

	# ---------------------------------------------------------
	# ALT CAMERA (windshield cam IN FRONT of car)
	# ---------------------------------------------------------
		# ---------------------------------------------------------
	# FRONT SHOWCASE CAMERA
	# Same camera used during countdown "3"
	# ---------------------------------------------------------
	if front_cam_mode:

		var front_pos := car_pos + forward * 5.0 + Vector3.UP * 1.5

		global_position = global_position.lerp(
			front_pos + shake_offset,
			delta * smooth_speed
		)

		var look_target := car_pos.lerp(
		car_pos + car_forward * 2.0,
			0.5
		)

		look_at(look_target, Vector3.UP)

		return
	if view == View.WINDSHIELD:
		var forward_dist := car_pos.distance_to(forward_ref.global_transform.origin)

		var base := car_pos
		base += target.global_transform.basis.x * windshield_offset.x
		base.y += windshield_offset.y
		base += car_forward * (forward_dist * 0.35)

		global_transform.origin = global_transform.origin.lerp(base + shake_offset, delta * smooth_speed)

		# Look forward normally
		look_at(car_pos + car_forward * 3.0, Vector3.UP)

		# Apply rear-view rotation if toggled
		if rear_view:
			rotate_y(deg_to_rad(180))

		return
#Good

	# ---------------------------------------------------------
	# NORMAL CHASE CAMERA
	# ---------------------------------------------------------
	if target is CarController:
		forward = forward.rotated(Vector3.UP, -(target as CarController).slip_angle * DRIFT_VIEW)
	var ideal_pos := car_pos - forward * chase_distance
	ideal_pos.y += chase_height

	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(car_pos, ideal_pos)
	query.exclude = [target]
	query.collision_mask &= ~CarController.HIGH_WALLS      # those can't be seen

	var hit := space.intersect_ray(query)
	var final_pos := ideal_pos

	if hit:
		var wall_pos :Vector3 = hit.position + hit.normal * collision_offset
		var wall_dist := car_pos.distance_to(wall_pos)

		if wall_dist < min_distance:
			final_pos = car_pos - forward * min_distance
			final_pos.y += chase_height
		else:
			final_pos = wall_pos

	global_transform.origin = global_transform.origin.lerp(final_pos + shake_offset, delta * smooth_speed)

	# Look forward normally
	look_at(car_pos, Vector3.UP)

	# Apply rear-view rotation if toggled
	if rear_view:
		rotate_y(deg_to_rad(180))
func set_countdown_view(stage:int):
	countdown_mode = true
	countdown_stage = stage

func end_countdown_view():
	countdown_mode = false


## Only the car you sit in ever loads its cabin. False if it has none.
func _load_interior() -> bool:
	if _interior:
		return true
	if not current:
		return false
	var shell := target.get_node_or_null("ModelRoot/Body/Shell") as MeshInstance3D
	if shell == null or shell.mesh == null:
		return false
	var path := shell.mesh.resource_path.get_base_dir() + "/interior.tscn"
	if not ResourceLoader.exists(path):
		return false
	_interior = (load(path) as PackedScene).instantiate()
	_interior.car = target
	target.get_node("ModelRoot").add_child(_interior)
	return true


func _show_interior(on: bool) -> void:
	if _interior == null or _interior.visible == on:
		return
	_interior.set_shown(on)
	if on:
		_outside_near = near
		near = INTERIOR_NEAR
	elif _outside_near > 0.0:
		near = _outside_near


## Where the driver's head has moved to, sideways, up and back.
func _head_movement(delta: float, nitro_on: bool, speed_shake: float) -> Vector3:
	_pushed_back = lerpf(_pushed_back, 1.0 if nitro_on else 0.0, 1.0 - exp(-delta * 4.0))
	var t := Time.get_ticks_msec() * 0.001
	var tremble := HEAD_TREMBLE * (_pushed_back + speed_shake / 0.03)
	var jolt := HEAD_JOLT * pow(clampf(impact_shake, 0.0, 1.0), 2.0)
	var metre: float = _interior.unit * _interior.global_basis.x.length()
	return Vector3(
		sin(t * 23.0) * tremble + sin(t * 21.0) * jolt,
		cos(t * 31.0) * tremble + cos(t * 27.0) * jolt * 0.6,
		HEAD_PUSHED_BACK * _pushed_back) * metre


func _sit_inside(shake: Vector3) -> void:
	var eye: Transform3D = _interior.eye(rear_view)
	var full := eye.basis.orthonormalized()
	var level := Basis.looking_at(-full.z, Vector3.UP)
	var head := level.slerp(full, INTERIOR_LEAN).orthonormalized()
	global_transform = Transform3D(head, eye.origin + head * shake)
