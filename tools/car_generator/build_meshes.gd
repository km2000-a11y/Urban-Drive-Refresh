extends SceneTree
# usage: godot --headless --path <project> -s build_meshes.gd -- <json_dir> <res_dir(res://...)>
func _init():
	var args := OS.get_cmdline_user_args()
	var src: String = args[0]
	var dst: String = args[1]
	var uids := {}
	_walk(src, src, dst, uids)
	var f := FileAccess.open(src + "/uids.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(uids, "  "))
	quit()

func _walk(root: String, dir: String, dst: String, uids: Dictionary):
	var d := DirAccess.open(dir)
	for sub in d.get_directories():
		_walk(root, dir + "/" + sub, dst, uids)
	for fn in d.get_files():
		if not fn.ends_with(".json") or fn == "uids.json":
			continue
		var rel := (dir + "/" + fn).substr(root.length() + 1).get_basename()
		var out_path := dst + "/" + rel + ".res"
		DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
		var mesh := _build(dir + "/" + fn)
		var uid := ResourceLoader.get_resource_uid(out_path)
		if uid == ResourceUID.INVALID_ID:
			uid = ResourceUID.create_id()
		var err := ResourceSaver.save(mesh, out_path, ResourceSaver.FLAG_COMPRESS)
		if err != OK:
			push_error("save failed " + out_path)
		uids[out_path] = ResourceUID.id_to_text(ResourceLoader.get_resource_uid(out_path))

func _mat(name: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = name
	match name:
		"paint":
			m.albedo_color = Color(0.5, 0.5, 0.5)
			m.roughness = 0.3
			m.metallic = 0.4
		"glossy":
			m.vertex_color_use_as_albedo = true
			m.roughness = 0.08
			m.metallic = 0.2
			m.metallic_specular = 0.9
		"matte":
			m.vertex_color_use_as_albedo = true
			m.roughness = 0.85
		"lights":
			m.vertex_color_use_as_albedo = true
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		"rim":
			m.vertex_color_use_as_albedo = true
			m.metallic = 0.75
			m.roughness = 0.28
		"tire":
			m.vertex_color_use_as_albedo = true
			m.roughness = 0.95
	return m

func _build(path: String) -> ArrayMesh:
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	var mesh := ArrayMesh.new()
	for s in data["surfaces"]:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray()
		var fv: Array = s["v"]; var fn: Array = s["n"]; var fc: Array = s["c"]
		for i in range(0, fv.size(), 3):
			v.append(Vector3(fv[i], fv[i + 1], fv[i + 2]))
			n.append(Vector3(fn[i], fn[i + 1], fn[i + 2]))
			c.append(Color(fc[i], fc[i + 1], fc[i + 2]))
		var idx := PackedInt32Array(s["i"])
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_COLOR] = c
		arr[Mesh.ARRAY_INDEX] = idx
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var si := mesh.get_surface_count() - 1
		mesh.surface_set_name(si, s["name"])
		mesh.surface_set_material(si, _mat(s["name"]))
	if data.has("exhaust_tips"):
		var tips := PackedVector3Array()
		for tip: Array in data["exhaust_tips"]:
			tips.append(Vector3(tip[0], tip[1], tip[2]))
		mesh.set_meta("exhaust_tips", tips)
		mesh.set_meta("exhaust_radius", data["exhaust_radius"])
	return mesh
