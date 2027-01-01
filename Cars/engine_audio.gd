class_name EngineAudio
extends Node3D
## A car's engine sound. Its loops are of the engine at a few speeds; the two nearest the real revs
## are played, each sped up or slowed down to match them exactly. The player's car fades between
## foot-down and foot-off loops and adds its turbo; other cars make do with two loops.

const FOLDER := "res://Audio/Engines/"
const SILENT_DB := -80.0
const IDLE_DB := -18.0
const ON_DB := -6.0                   # at the red line, foot down
const OFF_DB := -12.0                 # the same with your foot off
const TURBO_DB := -22.0              # a thin whistle under the engine
const OTHERS_DB := -3.0               # other cars, next to your own
const NITRO_DB := 3.0
const LITE := [1, 2]                  # the loops of `on` that other cars use
const SHIFT_CUT := 0.14               # s the engine eases off in a gear change

static var _turbo_loop: AudioStreamWAV = null

var throttle := 0.0
var sound: EngineSound = null
var _car: CarController = null
var _loops: Array[AudioStreamWAV] = []           # `on`, then `off`, then the turbo
var _keys := PackedStringArray()
var _speeds := PackedFloat32Array()              # how fast and how loud each of them plays now
var _levels := PackedFloat32Array()              # dB
var _players: Array[AudioStreamPlayer3D] = []    # one for each loop, except in a browser
var _web: EngineWeb = null
var _on_rpm := PackedFloat32Array()
var _turbo := -1                                 # its place in _loops
var _revs := 0.0
var _load := 0.0
var _boost := 0.0
var _cut := 0.0
var _was_shifting := false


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
	var key := car.scene_file_path.get_file().get_basename()
	for i in sound.on.size():
		if lite and sound.on.size() > LITE.size() and i not in LITE:
			continue
		_add_loop(sound.on[i], "%s_on%d" % [key, i])
		_on_rpm.append(sound.on_rpm[i])
	if lite:
		return
	for i in sound.off.size():
		_add_loop(sound.off[i], "%s_off%d" % [key, i])
	if sound.turbo > 0.0:
		if _turbo_loop == null:
			_turbo_loop = load(FOLDER + "turbo.res")
		_turbo = _loops.size()
		_add_loop(_turbo_loop, "turbo")


func _add_loop(loop: AudioStreamWAV, key: String) -> void:
	_loops.append(loop)
	_keys.append(key)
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
	for p in _players:                    # together, so neighbouring loops stay in step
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
	var idle := _car.idle_rpm
	var span := maxf(_car.max_rpm - idle, 1.0)
	_revs = lerpf(_revs, clampf((_car.rpm - idle) / span, 0.0, 1.0), 1.0 - exp(-delta * 14.0))
	var rpm := idle + span * _revs
	if _car.shifting and not _was_shifting:
		_cut = SHIFT_CUT
	_was_shifting = _car.shifting
	_cut = maxf(_cut - delta, 0.0)
	var foot := clampf(throttle, 0.0, 1.0) * (0.3 if _cut > 0.0 else 1.0)
	_load = lerpf(_load, foot, 1.0 - exp(-delta * 10.0))

	var on := db_to_linear(lerpf(IDLE_DB, ON_DB, pow(_revs, 0.6)) + sound.loud + (NITRO_DB if _car.nitro_active else 0.0))
	var off := db_to_linear(lerpf(IDLE_DB, OFF_DB, pow(_revs, 0.6)) + sound.loud)
	if _loops.size() == _on_rpm.size():
		_blend(0, _on_rpm, rpm, lerpf(off, on, _load) * db_to_linear(OTHERS_DB))
	else:
		_blend(0, _on_rpm, rpm, on * sin(_load * PI * 0.5))
		_blend(_on_rpm.size(), sound.off_rpm, rpm, off * cos(_load * PI * 0.5))
	if _turbo >= 0:
		var wanted := foot * smoothstep(0.1, 0.6, _revs)
		_boost = lerpf(_boost, wanted, 1.0 - exp(-delta * (2.4 if wanted > _boost else 5.0)))
		_speeds[_turbo] = 0.55 + 0.6 * _boost
		_levels[_turbo] = maxf(linear_to_db(sound.turbo * _boost * _boost) + TURBO_DB, SILENT_DB)
	if _web:
		_send_to_browser()
		return
	for i in _players.size():
		_players[i].pitch_scale = _speeds[i]
		_players[i].volume_db = _levels[i]


## Plays each loop at the engine's speed; only the two around it are let through.
func _blend(first: int, at: PackedFloat32Array, rpm: float, level: float) -> void:
	var last := at.size() - 1
	for i in at.size():
		var share := 1.0
		if i > 0 and rpm < at[i]:
			share = sin(smoothstep(0.1, 0.9, log(rpm / at[i - 1]) / log(at[i] / at[i - 1])) * PI * 0.5)
		elif i < last and rpm > at[i]:
			share = cos(smoothstep(0.1, 0.9, log(rpm / at[i]) / log(at[i + 1] / at[i])) * PI * 0.5)
		_speeds[first + i] = clampf(rpm / at[i], 0.05, 8.0)
		_levels[first + i] = maxf(linear_to_db(share * level), SILENT_DB)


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
