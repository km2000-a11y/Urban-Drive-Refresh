class_name EngineAudio
extends Node3D
## A car's engine sound. All its loops play at once, each sped up or slowed down to the engine's
## real revs, and only the ones nearest those revs are heard. They start together, so the
## cylinders of neighbouring loops stay in step while one fades into the next.
## The player's car has every loop, a turbo and exhaust pops; other cars make do with two loops.

const FOLDER := "res://Audio/Engines/"
const TRIM_DB := -14.0
const SILENT_DB := -80.0
const LITE := [1, 4]                  # the loops of `on` that other cars use
const LITE_DB := -3.0                 # other cars, next to your own
const NITRO_DB := 3.0
const SHIFT_CUT := 0.14               # s the engine goes quiet in a gear change
const POP_TIME := 0.8                 # s of crackling after you lift off

static var _shared: EngineSound = null

var throttle := 0.0
var sound: EngineSound = null
var _car: CarController = null
var _loops: Array[AudioStreamWAV] = []           # `on`, then `off`, then the turbo whistle
var _keys := PackedStringArray()
var _speeds := PackedFloat32Array()              # how fast and how loud each of them plays now
var _levels := PackedFloat32Array()              # dB
var _players: Array[AudioStreamPlayer3D] = []    # one for each loop, except in a browser
var _web: EngineWeb = null
var _off_from := 0
var _spool := -1
var _on_rpm := PackedFloat32Array()
var _on_db := PackedFloat32Array()
var _dump: AudioStreamPlayer3D = null
var _pop: AudioStreamPlayer3D = null
var _load := 0.0
var _boost := 0.0
var _cut := 0.0
var _was_shifting := false
var _pop_left := 0.0
var _next_pop := 0.0
var _lifted := true
var _time := randf() * 10.0


static func for_car(scene_path: String) -> EngineSound:
	var path := FOLDER + scene_path.get_file().get_basename() + ".res"
	return load(path) as EngineSound if ResourceLoader.exists(path) else null


func setup(car: CarController, lite: bool) -> void:
	_car = car
	name = "EngineAudio"
	sound = for_car(car.scene_file_path)
	if sound == null:
		push_warning("No engine sound for " + car.scene_file_path)
		return
	for i in sound.on.size():
		if lite and sound.on.size() > LITE.size() and i not in LITE:
			continue
		_add_loop(sound.on[i], "on%d" % i)
		_on_rpm.append(sound.on_rpm[i])
		_on_db.append(sound.on_db[i])
	_off_from = _loops.size()
	if lite:
		return
	for i in sound.off.size():
		_add_loop(sound.off[i], "off%d" % i)
	if _shared == null:
		_shared = load(FOLDER + "shared.res")
	if sound.turbo > 0.0:
		_spool = _loops.size()
		_add_loop(_shared.shared[0], "")
		if sound.dump > 0.0:
			_dump = _player(_shared.shared[1])
	if sound.pops > 0.0:
		_pop = _player(_shared.shared[2])


func _add_loop(loop: AudioStreamWAV, part: String) -> void:
	_loops.append(loop)
	_keys.append("spool" if part.is_empty() else _car.scene_file_path.get_file().get_basename() + "_" + part)
	_speeds.append(1.0)
	_levels.append(SILENT_DB)


## A speaker with the same reach as the RevPlayer placed in the car's scene.
func _player(stream: AudioStream) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	var like: AudioStreamPlayer3D = _car.RevPlayer
	p.stream = stream
	p.unit_size = like.unit_size
	p.max_distance = like.max_distance
	p.attenuation_model = like.attenuation_model
	p.attenuation_filter_cutoff_hz = like.attenuation_filter_cutoff_hz
	p.position = like.position
	p.volume_db = SILENT_DB
	if AudioServer.get_bus_index("Engine") != -1:
		p.bus = "Engine"                  # follows the car-sound volume slider
	add_child(p)
	return p


func _ready() -> void:
	if OS.has_feature("web"):
		if not _loops.is_empty():
			_web = EngineWeb.new(get_instance_id(), _keys, _loops)
		return
	for loop in _loops:
		_players.append(_player(loop))
	for p in _players:
		p.play()


func _notification(what: int) -> void:
	if _web and what == NOTIFICATION_PAUSED:
		_web.quiet()


func _exit_tree() -> void:
	if _web:
		_web.remove()
		_web = null


func _process(delta: float) -> void:
	if sound == null:
		return
	_time += delta
	var revs := clampf((_car.rpm - _car.idle_rpm) / maxf(_car.max_rpm - _car.idle_rpm, 1.0), 0.0, 1.0)
	# An idling engine hunts a little.
	var rpm := maxf(_car.rpm, 300.0) * (1.0 + 0.012 * (1.0 - revs) * sin(_time * 5.3) * sin(_time * 1.9))
	if _car.shifting and not _was_shifting:
		_cut = SHIFT_CUT
	_was_shifting = _car.shifting
	_cut = maxf(_cut - delta, 0.0)
	var foot := clampf(throttle, 0.0, 1.0) * (0.15 if _cut > 0.0 else 1.0)
	_load = lerpf(_load, foot, 1.0 - exp(-delta * 16.0))

	var extra := NITRO_DB if _car.nitro_active else 0.0
	if _off_from == _loops.size():
		_blend(0, _on_rpm, _on_db, rpm, lerpf(0.35, 1.0, _load), extra + LITE_DB)
	else:
		_blend(0, _on_rpm, _on_db, rpm, sin(_load * PI * 0.5), extra)
		_blend(_off_from, sound.off_rpm, sound.off_db, rpm, cos(_load * PI * 0.5), 0.0)
		_update_turbo(delta, foot, revs)
		_update_pops(delta, foot, revs)
	if _web:
		_send_to_browser()
		return
	for i in _players.size():
		_players[i].pitch_scale = _speeds[i]
		_players[i].volume_db = _levels[i]


## The browser isn't told about the camera or the volume sliders, so work those in here.
func _send_to_browser() -> void:
	var camera := get_viewport().get_camera_3d()
	var bus := AudioServer.get_bus_index("Engine")
	if camera == null or AudioServer.is_bus_mute(0) or (bus != -1 and AudioServer.is_bus_mute(bus)):
		_web.quiet()
		return
	var like: AudioStreamPlayer3D = _car.RevPlayer
	var from := camera.to_local(like.global_position)
	var reach := like.unit_size / maxf(from.length(), 0.01)
	var slider := db_to_linear(AudioServer.get_bus_volume_db(0) + (AudioServer.get_bus_volume_db(bus) if bus != -1 else 0.0))
	var data := PackedFloat32Array()
	for i in _loops.size():
		data.append(_speeds[i])
		data.append(0.0 if _levels[i] <= SILENT_DB else minf(db_to_linear(_levels[i]) * reach, 1.41))
	_web.update(slider, from.normalized().x * 0.6, data)


## Plays each loop at the engine's speed; only the two around it are let through.
func _blend(first: int, at: PackedFloat32Array, db: PackedFloat32Array, rpm: float, level: float, extra: float) -> void:
	var last := at.size() - 1
	for i in at.size():
		var share := 1.0
		if i > 0 and rpm < at[i]:
			share = smoothstep(0.15, 0.85, log(rpm / at[i - 1]) / log(at[i] / at[i - 1]))
			share = pow(sin(share * PI * 0.5), 1.4)
		elif i < last and rpm > at[i]:
			share = smoothstep(0.15, 0.85, log(rpm / at[i]) / log(at[i + 1] / at[i]))
			share = pow(cos(share * PI * 0.5), 1.4)
		share *= level
		_speeds[first + i] = clampf(rpm / at[i], 0.05, 8.0)
		_levels[first + i] = maxf(linear_to_db(share) + db[i] + TRIM_DB + extra, SILENT_DB) if share > 0.001 else SILENT_DB


func _update_turbo(delta: float, foot: float, revs: float) -> void:
	if _spool < 0:
		return
	var wanted := foot * smoothstep(0.08, 0.5, revs)
	if _dump and foot < 0.1 and _boost > 0.45 and not _dump.playing:
		_dump.pitch_scale = randf_range(0.94, 1.06)
		_dump.volume_db = linear_to_db(sound.dump * _boost) - 13.0
		_dump.play()
		_boost *= 0.4
	_boost = lerpf(_boost, wanted, 1.0 - exp(-delta * (2.4 if wanted > _boost else 4.0)))
	_speeds[_spool] = 0.4 + 0.75 * _boost
	_levels[_spool] = linear_to_db(maxf(sound.turbo * _boost * _boost, 0.0001)) - 22.0


func _update_pops(delta: float, foot: float, revs: float) -> void:
	if _pop == null:
		return
	if foot > 0.5 and _cut <= 0.0:
		_lifted = false
	elif foot < 0.2 and not _lifted:
		_lifted = true
		if revs > 0.5:
			_pop_left = POP_TIME * (0.25 if _cut > 0.0 else 1.0)
			_next_pop = randf_range(0.03, 0.12)
	_pop_left -= delta
	_next_pop -= delta
	if _pop_left <= 0.0 or _next_pop > 0.0:
		return
	_next_pop = randf_range(0.05, 0.2) / maxf(sound.pops, 0.2)
	_pop.stream = _shared.shared[2 + randi() % 3]
	_pop.pitch_scale = randf_range(0.8, 1.3)
	_pop.volume_db = linear_to_db(sound.pops * randf_range(0.3, 1.0)) - 8.0
	_pop.play()
