extends Node
## Scuffs the paint and cracks the windshield, more the harder a car is hit. Looks only.
## Added by base_car.gd at a car's first real knock; a new race starts with a clean car.
## The windshield glass is Models/Cars/<car>/windscreen.res (tools/car_generator/interiors.py).

const LEAST_HIT := 2.5            # m/s: softer touches leave no mark
const WRITE_OFF_HIT := 45.0       # m/s: one hit this hard does everything at once
const MARKS := 10                 # scuffs kept; new ones go over the oldest
const CRACK_FROM := [0.30, 0.55, 0.80]     # total damage at which each crack appears
const SCRAPE_WORST := 0.28       # rubbing alone gets no further than this
const CRACK_HIT := 14.0           # m/s: a single hit this hard cracks the glass anyway

var amount := 0.0                 # 0 = clean, 1 = as bad as it looks
var cracks := 0

var _car: Node3D
var _paint: Array = []            # [mesh instance, material, marks]
var _next_mark := 0
var _glass_material: ShaderMaterial
var _glass_faces := PackedVector3Array()
var _crack_marks := PackedVector4Array()


func _ready() -> void:
	_car = get_parent()
	for path in ["ModelRoot/Body/Shell", "ModelRoot/BodyKit1/Kit", "ModelRoot/BodyKit2/Kit"]:
		var part := _car.get_node_or_null(path) as MeshInstance3D
		if part == null:
			continue
		var material := ShaderMaterial.new()
		material.shader = preload("res://Cars/scuffs.gdshader")
		var marks := PackedVector4Array()
		marks.resize(MARKS)
		part.material_overlay = material
		_paint.append([part, material, marks])


## scrape: rubbing along a wall. It wears the paint but never breaks glass.
func hit(speed: float, at: Vector3, scrape := false) -> void:
	var severity := clampf((speed - LEAST_HIT) / (WRITE_OFF_HIT - LEAST_HIT), 0.02, 1.0)
	amount = maxf(amount, minf(amount + severity * 0.9, SCRAPE_WORST if scrape else 1.0))
	for entry in _paint:
		var part: MeshInstance3D = entry[0]
		var box := part.get_aabb()
		# The mark goes on the bodywork nearest the hit.
		var local := (part.global_transform.affine_inverse() * at).clamp(box.position, box.end)
		local.y = clampf(local.y, box.position.y + box.size.y * 0.2, box.position.y + box.size.y * 0.6)
		var size := _car.global_basis.x.length() * lerpf(0.10, 0.42, sqrt(severity))
		entry[2][_next_mark] = Vector4(local.x, local.y, local.z, size)
		var material: ShaderMaterial = entry[1]
		material.set_shader_parameter("marks", entry[2])
		material.set_shader_parameter("amount", amount)
		material.set_shader_parameter("to_size", part.global_basis.get_scale().abs())
	_next_mark = (_next_mark + 1) % MARKS
	if scrape:
		return
	var wanted := 0
	for from in CRACK_FROM:
		if amount >= from:
			wanted += 1
	if speed >= CRACK_HIT:
		wanted = maxi(wanted, 1)
	while cracks < wanted and _add_crack(at):
		pass


func _add_crack(at: Vector3) -> bool:
	if _glass_material == null and not _find_glass():
		return false
	# Somewhere on the glass, on the side the hit came from.
	var glass := _car.get_node("ModelRoot/Windscreen") as MeshInstance3D
	var from := glass.global_transform.affine_inverse() * at
	var best := Vector3.ZERO
	var best_d := INF
	for i in 6:
		var f := (randi() % (_glass_faces.size() / 3)) * 3
		var u := randf_range(0.15, 0.7)
		var v := randf_range(0.1, 0.85 - u)
		var p := _glass_faces[f] * (1.0 - u - v) + _glass_faces[f + 1] * u + _glass_faces[f + 2] * v
		var d := absf(p.x - from.x)
		if d < best_d:
			best_d = d
			best = p
	_crack_marks[cracks] = Vector4(best.x, best.y, best.z, randf() * 100.0 + 1.0)
	cracks += 1
	_glass_material.set_shader_parameter("cracks", _crack_marks)
	_glass_material.set_shader_parameter("reach", _car.global_basis.x.length() * lerpf(0.10, 0.34, amount))
	return true


func _find_glass() -> bool:
	var shell := _car.get_node_or_null("ModelRoot/Body/Shell") as MeshInstance3D
	if shell == null or shell.mesh == null:
		return false
	var path := shell.mesh.resource_path.get_base_dir() + "/windscreen.res"
	if not ResourceLoader.exists(path):
		return false
	var glass := MeshInstance3D.new()
	glass.name = "Windscreen"
	glass.mesh = load(path)
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glass_material = ShaderMaterial.new()
	_glass_material.shader = preload("res://Cars/cracks.gdshader")
	_glass_material.render_priority = 1      # after the window glass behind it
	glass.material_override = _glass_material
	_car.get_node("ModelRoot").add_child(glass)
	_glass_material.set_shader_parameter("to_size", glass.global_basis.get_scale().abs())
	_glass_faces = glass.mesh.get_faces()
	_crack_marks.resize(3)
	return not _glass_faces.is_empty()
