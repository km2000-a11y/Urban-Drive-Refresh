extends Node3D
# Nitrous flames, one from every exhaust pipe the car really has. Where the pipes end is stored
# with the model: metadata "exhaust_tips" and "exhaust_radius" on Models/Cars/<car>/details.res.

const LENGTH := 0.62          # a steady flame, in game units (a car is about 1.7 long)
const BURST_LENGTH := 0.45    # added by a burst: nitrous on, a gear change, nitrous off
const BURST_TIME := 0.22      # s
const FLICKER_RATE := 22.0    # new lengths per second
const WIDTH := 2.9            # in pipe radii
const BURST_WIDTH := 1.3
const SMALLEST_PIPE := 0.019  # thin pipes still get a flame you can see
const GLOW_SIZE := 18.0       # the glow round each flame, in pipe radii

static var _cone: ArrayMesh

var _car: CarController
var _pipes: Array[MeshInstance3D] = []
var _glows: Array[MeshInstance3D] = []
var _length: Array[float] = []      # each pipe flickers by itself
var _light: OmniLight3D
var _radius := 0.02
var _burst := 0.0
var _was_open := false
var _was_shifting := false
var _next_flicker := 0.0

## The ends of the car's exhaust pipes, in the car's own space.
static func tips_of(car: Node3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	var details := car.get_node_or_null("ModelRoot/Details") as MeshInstance3D
	if details and details.mesh and details.mesh.has_meta("exhaust_tips"):
		var root: Node3D = car.get_node("ModelRoot")
		for tip: Vector3 in details.mesh.get_meta("exhaust_tips"):
			out.append(root.transform * details.transform * tip)
	return out

func setup(car: CarController, with_light: bool) -> void:
	_car = car
	name = "ExhaustFlames"
	var tips := tips_of(car)
	if tips.is_empty():
		return
	var root: Node3D = car.get_node("ModelRoot")
	_radius = (root.get_node("Details") as MeshInstance3D).mesh.get_meta("exhaust_radius")
	_radius = maxf(_radius, SMALLEST_PIPE)
	# On the body, so the flames lean with the pipes.
	root.add_child(self)
	transform = root.transform.affine_inverse()
	var middle := Vector3.ZERO
	for tip in tips:
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://Cars/exhaust_flame.gdshader")
		mat.set_shader_parameter("seed", randf() * 50.0)
		var pipe := MeshInstance3D.new()
		pipe.mesh = _flame_mesh()
		pipe.material_override = mat
		pipe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pipe.position = tip - Vector3(0.0, 0.0, 0.02)     # it starts inside the pipe
		pipe.visible = false
		add_child(pipe)
		_pipes.append(pipe)
		_length.append(1.0)
		var glow_mat := ShaderMaterial.new()
		glow_mat.shader = preload("res://Cars/exhaust_glow.gdshader")
		var glow := MeshInstance3D.new()
		glow.mesh = QuadMesh.new()
		glow.material_override = glow_mat
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		glow.visible = false
		add_child(glow)
		_glows.append(glow)
		middle += tip / tips.size()
	if with_light:
		_light = OmniLight3D.new()
		_light.light_color = Color(1.0, 0.62, 0.35)
		_light.omni_range = 3.0
		_light.position = middle + Vector3(0.0, 0.05, 0.2)
		_light.visible = false
		add_child(_light)

func _process(delta: float) -> void:
	if _pipes.is_empty():
		return
	var flow := _car.nos_flow
	var open := flow > 0.5
	if open != _was_open or (open and _car.shifting and not _was_shifting):
		_burst = 1.0
	_was_open = open
	_was_shifting = _car.shifting
	_burst = maxf(_burst - delta / BURST_TIME, 0.0)

	var heat := maxf(flow, _burst)
	var lit := heat > 0.02
	_next_flicker -= delta
	var flicker := _next_flicker <= 0.0
	if flicker:
		_next_flicker = 1.0 / FLICKER_RATE
	for i in _pipes.size():
		var pipe := _pipes[i]
		pipe.visible = lit
		_glows[i].visible = lit
		if not lit:
			continue
		if flicker:
			_length[i] = randf_range(0.75, 1.15)
		var width := _radius * (WIDTH + BURST_WIDTH * _burst) * 0.8
		pipe.scale = Vector3(width, width, (LENGTH * flow + BURST_LENGTH * _burst) * _length[i] + 0.01)
		var mat: ShaderMaterial = pipe.material_override
		mat.set_shader_parameter("heat", heat)
		mat.set_shader_parameter("rich", _burst)
		_glows[i].position = pipe.position + Vector3(0.0, 0.0, 0.02 + 0.25 * pipe.scale.z)
		_glows[i].scale = Vector3.ONE * _radius * GLOW_SIZE * (1.0 + 0.5 * _burst) * (0.6 + 0.4 * _length[i])
		_glows[i].material_override.set_shader_parameter("heat", heat)
		_glows[i].material_override.set_shader_parameter("rich", _burst)
	if _light:
		_light.visible = lit
		_light.light_energy = (1.3 * flow + 2.4 * _burst) * _length[0]

# A spindle one unit long and one unit in radius at the pipe: widest a third of the way, then to a point.
static func _flame_mesh() -> ArrayMesh:
	if _cone:
		return _cone
	var profile := [[0.0, 0.80], [0.12, 1.05], [0.30, 1.25], [0.55, 1.05], [0.80, 0.60], [1.0, 0.10]]
	var sides := 10
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring: Array in profile:
		for k in sides + 1:
			var around := TAU * k / sides
			var out := Vector3(cos(around), sin(around), 0.0)
			st.set_normal(out)
			st.set_uv(Vector2(float(k) / sides, ring[0]))
			st.add_vertex(out * ring[1] + Vector3(0.0, 0.0, ring[0]))
	for r in profile.size() - 1:
		for k in sides:
			var a := r * (sides + 1) + k
			var b := a + sides + 1
			for index: int in [a, b, a + 1, a + 1, b, b + 1]:
				st.add_index(index)
	_cone = st.commit()
	_cone.custom_aabb = AABB(Vector3(-3, -3, -0.2), Vector3(6, 6, 1.6))
	return _cone
