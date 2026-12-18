extends Node
## Project health check. Run before every commit (see tools/check_project.ps1):
##   Godot --headless --path . res://tools/check_project.tscn
## Runs as a scene, not with --script, so the autoloads exist and scripts that use them compile.
##
## Checks:
##   1. every .gd compiles
##   2. every .tscn / .tres loads
##   3. every ext_resource in a scene/resource points at a file that exists (by path and by uid)
##   4. every "res://..." path written in a script exists
##   5. project.godot's main scene and autoloads exist
## Prints one line per problem, a summary, and exits with code 1 if anything failed.

const SKIP_DIRS := [".godot", ".git", "addons"]
const SKIP_FILES := ["res://tools/check_project.gd", "res://tools/check_project.tscn"]

var problems: Array[String] = []
var counts := {"scripts": 0, "scenes": 0, "refs": 0, "paths": 0}


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	var files: Array[String] = []
	_walk("res://", files)

	for f in files:
		if f in SKIP_FILES:
			continue
		if f.ends_with(".gd"):
			_check_script(f)
		elif f.ends_with(".tscn") or f.ends_with(".tres"):
			_check_ext_resources(f)
			_check_resource_loads(f)
	_check_project_settings()

	for p in problems:
		print("FAIL ", p)
	print("checked %d scripts, %d scenes/resources, %d file references, %d code paths in %.1f s" % [
		counts.scripts, counts.scenes, counts.refs, counts.paths, (Time.get_ticks_msec() - t0) / 1000.0])
	if problems.is_empty():
		print("HEALTH CHECK PASSED")
	else:
		print("HEALTH CHECK FAILED: %d problem(s)" % problems.size())
	get_tree().quit(0 if problems.is_empty() else 1)


func _walk(dir: String, out: Array[String]) -> void:
	# A folder with its own project.godot is a separate project Godot ignores; skip it too.
	if dir != "res://" and FileAccess.file_exists(dir.path_join("project.godot")):
		return
	for d in DirAccess.get_directories_at(dir):
		if d in SKIP_DIRS or d.begins_with("."):
			continue
		_walk(dir.path_join(d), out)
	for f in DirAccess.get_files_at(dir):
		out.append(dir.path_join(f))


func _check_script(path: String) -> void:
	counts.scripts += 1
	# Cached load: a second, uncached copy of a script that an autoload is already running
	# corrupts the engine's script state at shutdown ("Bad address index" errors).
	var s := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE) as GDScript
	if s == null or not s.can_instantiate():
		problems.append("script does not compile: " + path)
		return
	_check_code_paths(path)


## res:// paths typed into the code (preload, load, scene tables). Paths built with
## % or + are only partly literal, so anything with a format marker or ending in a
## folder separator is checked as a folder or skipped.
func _check_code_paths(path: String) -> void:
	var text := FileAccess.get_file_as_string(path)
	var re := RegEx.create_from_string("\"(res://[^\"]+)\"")
	var line_starts := _line_starts(text)
	for m in re.search_all(text):
		var p := m.get_string(1)
		if "%" in p or "{" in p:
			continue
		counts.paths += 1
		var ok := DirAccess.dir_exists_absolute(p) if p.ends_with("/") else ResourceLoader.exists(p) or FileAccess.file_exists(p)
		if not ok:
			problems.append("%s:%d refers to missing %s" % [path, _line_of(line_starts, m.get_start()), p])


func _check_ext_resources(path: String) -> void:
	var text := FileAccess.get_file_as_string(path)
	var line_starts := _line_starts(text)
	var re := RegEx.create_from_string("\\[ext_resource[^\\]]*\\]")
	var re_path := RegEx.create_from_string("path=\"([^\"]+)\"")
	var re_uid := RegEx.create_from_string("uid=\"(uid://[^\"]+)\"")
	for m in re.search_all(text):
		counts.refs += 1
		var tag := m.get_string()
		var pm := re_path.search(tag)
		var um := re_uid.search(tag)
		var line := _line_of(line_starts, m.get_start())
		var p := pm.get_string(1) if pm else ""
		var path_ok := p != "" and (ResourceLoader.exists(p) or FileAccess.file_exists(p))
		var uid_ok := false
		if um:
			var id := ResourceUID.text_to_id(um.get_string(1))
			uid_ok = id != ResourceUID.INVALID_ID and ResourceUID.has_id(id)
		# Godot falls back from a stale uid to the path, so either one resolving is fine.
		if not path_ok and not uid_ok:
			problems.append("%s:%d points at missing %s" % [path, line, p if p != "" else um.get_string(1)])


func _check_resource_loads(path: String) -> void:
	counts.scenes += 1
	var r := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE)
	if r == null:
		problems.append("does not load: " + path)


func _check_project_settings() -> void:
	var main := str(ProjectSettings.get_setting("application/run/main_scene", ""))
	if main == "" or not ResourceLoader.exists(main):
		problems.append("project.godot main scene is missing: " + main)
	for prop in ProjectSettings.get_property_list():
		var key: String = prop.name
		if not key.begins_with("autoload/"):
			continue
		var p := str(ProjectSettings.get_setting(key)).trim_prefix("*")
		if not ResourceLoader.exists(p):
			problems.append("project.godot autoload %s is missing: %s" % [key.trim_prefix("autoload/"), p])


func _line_starts(text: String) -> PackedInt32Array:
	var out := PackedInt32Array([0])
	var i := text.find("\n")
	while i != -1:
		out.append(i + 1)
		i = text.find("\n", i + 1)
	return out


## 1-based line number: how many line starts are at or before pos.
func _line_of(starts: PackedInt32Array, pos: int) -> int:
	return starts.bsearch(pos, false)
