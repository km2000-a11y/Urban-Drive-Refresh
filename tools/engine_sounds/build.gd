extends SceneTree
## Packs the loops made by refine.py into Audio/Engines, one compressed file per car:
##     godot --headless --path <project> -s tools/engine_sounds/build.gd -- <work folder>


func _init() -> void:
	var work: String = OS.get_cmdline_user_args()[0]
	var bad := int(ResourceSaver.save(_loop(work.path_join("turbo.wav")), "res://Audio/Engines/turbo.res", ResourceSaver.FLAG_COMPRESS) != OK)
	for file in DirAccess.get_files_at(work):
		if not file.ends_with(".json"):
			continue
		var car := file.get_basename()
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(work.path_join(file)))
		var s := EngineSound.new()
		for row: Array in d.on:
			s.on.append(_loop(work.path_join(row[0])))
			s.on_rpm.append(row[1])
		for row: Array in d.off:
			s.off.append(_loop(work.path_join(row[0])))
			s.off_rpm.append(row[1])
		s.loud = d.loud
		s.turbo = d.turbo
		s.diesel = d.diesel
		bad += int(ResourceSaver.save(s, "res://Audio/Engines/" + car + ".res", ResourceSaver.FLAG_COMPRESS) != OK)
	print("engine sounds packed, problems: ", bad)
	quit(bad)


func _loop(path: String) -> AudioStreamWAV:
	# compress/mode 2 is QOA: a fifth of the size. edit/loop_mode 2 repeats.
	return AudioStreamWAV.load_from_file(path, {"compress/mode": 2, "edit/loop_mode": 2, "edit/trim": false, "edit/normalize": false, "edit/loop_begin": 0, "edit/loop_end": -1, "force/8_bit": false, "force/mono": false, "force/max_rate": false})
