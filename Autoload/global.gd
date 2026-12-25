extends Node

var speed: float = 0.0
var gear: int = 1
var speed_unit: String = "km/h"
var tachometer: int = 0

var nitro_bottles: int = 0
var nitro_active := false
var nitro_timer := 0.0


# =========================================================
# AI DIFFICULTY (0 = Easy, 1 = Normal, 2 = Hard), saved in user://gameplay_settings.cfg
# =========================================================
const SETTINGS_PATH := "user://gameplay_settings.cfg"  # own file: Localization rewrites settings.cfg
var ai_difficulty: int = 1

# Per difficulty: [easy, normal, hard]
const AI_THROTTLE := [0.9, 1.0, 1.0]        # target-speed multiplier
const AI_CORNER_SPEED := [0.85, 1.05, 1.12]  # cornering speed multiplier
const AI_NITRO_CHANCE := [0.3, 1.0, 1.5]    # nitro-use multiplier
# How much an AI that leads the player eases off (catch-up help for the player).
# AI behind the player still speed up the same on every level.
const AI_LEAD_EASE := [0.25, 0.04, 0.0]
# The same for an AI that is getting away (see CarAI.AHEAD_GAP).
const AI_LEASH := [0.50, 0.42, 0.28]
# How long opponents defend their place, as a share of CarController.ai_hold_laps.
const AI_HOLD := [0.45, 1.0, 1.15]
# How hard opponents behind the player chase (0..1, see CarAI._fight_push()).
const AI_CHASE := [0.35, 0.8, 1.0]
# Share of its speed an AI racer keeps when it runs straight into a civilian car.
const AI_TRAFFIC_HIT_KEPT := [0.70, 0.80, 0.88]

func _ready() -> void:
	load_settings()
	ensure_audio_buses()

func set_ai_difficulty(level: int) -> void:
	ai_difficulty = clampi(level, 0, 2)
	save_settings()

func ai_throttle_mult() -> float:
	return AI_THROTTLE[ai_difficulty]

func ai_corner_mult() -> float:
	return AI_CORNER_SPEED[ai_difficulty]

func ai_nitro_chance() -> float:
	return AI_NITRO_CHANCE[ai_difficulty]

func ai_lead_ease() -> float:
	return AI_LEAD_EASE[ai_difficulty]

func ai_leash() -> float:
	return AI_LEASH[ai_difficulty]

func ai_hold() -> float:
	return AI_HOLD[ai_difficulty]

func ai_chase() -> float:
	return AI_CHASE[ai_difficulty]

func ai_traffic_hit_kept() -> float:
	return AI_TRAFFIC_HIT_KEPT[ai_difficulty]

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("gameplay", "ai_difficulty", ai_difficulty)
	cfg.save(SETTINGS_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		ai_difficulty = clampi(int(cfg.get_value("gameplay", "ai_difficulty", 1)), 0, 2)
		controls_hint_races = int(cfg.get_value("gameplay", "controls_hint_races", 0))
		music_volume = int(cfg.get_value("audio", "music", 80))
		engine_volume = int(cfg.get_value("audio", "engine", 80))


# =========================================================
# CONTROLS HINT: the controls card shows during the countdown
# of a player's first few races (see UI/race_overlay.gd).
# =========================================================
var controls_hint_races: int = 0

func count_race_for_controls_hint() -> void:
	controls_hint_races += 1
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("gameplay", "controls_hint_races", controls_hint_races)
	cfg.save(SETTINGS_PATH)


# =========================================================
# AUDIO: separate Music and Engine volume (Master stays in volume.cfg,
# owned by the main menu). A "Music" bus is created at start-up;
# MusicManager plays on it, car engines play on the "Engine" bus.
# =========================================================
var music_volume: int = 80
var engine_volume: int = 80

func ensure_audio_buses() -> void:
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, "Music")
		AudioServer.set_bus_send(i, "Master")
	apply_bus_volumes()

func set_music_volume(pct: int) -> void:
	music_volume = clampi(pct, 0, 100)
	apply_bus_volumes()
	_save_audio()

func set_engine_volume(pct: int) -> void:
	engine_volume = clampi(pct, 0, 100)
	apply_bus_volumes()
	_save_audio()

func apply_bus_volumes() -> void:
	_set_bus_percent("Music", music_volume)
	_set_bus_percent("Engine", engine_volume)

func _set_bus_percent(bus_name: String, pct: int) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_mute(idx, pct <= 0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(pct / 100.0, 0.0001)))

func _save_audio() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "engine", engine_volume)
	cfg.save(SETTINGS_PATH)
