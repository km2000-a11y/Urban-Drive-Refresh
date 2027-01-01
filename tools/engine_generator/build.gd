extends SceneTree
## Packs the loops made by render.py into Audio/Engines, one compressed file per car:
##     godot --headless --path <project> -s tools/engine_generator/build.gd -- <work folder>


func _init() -> void:
	var work: String = OS.get_cmdline_user_args()[0]
	var bad := 0
	for file in DirAccess.get_files_at(work):
		if not file.ends_with(".json"):
			continue
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(work.path_join(file)))
		var s := EngineSound.new()
		for row: Array in d.on:
			s.on.append(_loop(work.path_join(row[0]), true))
			s.on_rpm.append(row[1])
			s.on_db.append(row[2])
		for row: Array in d.get("off", []):
			s.off.append(_loop(work.path_join(row[0]), true))
			s.off_rpm.append(row[1])
			s.off_db.append(row[2])
		s.turbo = d.turbo
		s.dump = d.dump
		s.pops = d.pops
		s.diesel = d.diesel
		bad += int(_save(s, file.get_basename()) != OK)
	var shared := EngineSound.new()
	shared.shared.append(_loop(work.path_join("spool.wav"), true))
	for part in ["dump", "pop0", "pop1", "pop2"]:
		shared.shared.append(_loop(work.path_join(part + ".wav"), false))
	bad += int(_save(shared, "shared") != OK)
	print("engine sounds packed, problems: ", bad)
	quit(bad)


func _loop(path: String, repeat: bool) -> AudioStreamWAV:
	# compress/mode 2 is QOA: a fifth of the size. edit/loop_mode: 2 repeats, 1 doesn't.
	return AudioStreamWAV.load_from_file(path, {"compress/mode": 2, "edit/loop_mode": 2 if repeat else 1, "edit/trim": false, "edit/normalize": false, "edit/loop_begin": 0, "edit/loop_end": -1, "force/8_bit": false, "force/mono": false, "force/max_rate": false})


func _save(s: EngineSound, file: String) -> Error:
	return ResourceSaver.save(s, "res://Audio/Engines/" + file + ".res", ResourceSaver.FLAG_COMPRESS)
