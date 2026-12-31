extends Node

var SPEED_UNIT: String = "kmh"  # "kmh" or "mph"
var MECHANICAL := false         # start every race with the mechanical gearbox

func _ready() -> void:
	load_unit()
	print("Loaded speed unit:", SPEED_UNIT)

func set_unit(unit: String) -> void:
	if unit in ["kmh", "mph"]:
		SPEED_UNIT = unit
		save_unit()

func set_mechanical(on: bool) -> void:
	MECHANICAL = on
	save_unit()

func save_unit() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("speed", "unit", SPEED_UNIT)
	cfg.set_value("gearbox", "mechanical", MECHANICAL)
	cfg.save("user://speed_settings.cfg")

func load_unit() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://speed_settings.cfg") == OK:
		var saved: String = cfg.get_value("speed", "unit", "kmh")
		if saved in ["kmh", "mph"]:
			SPEED_UNIT = saved
		MECHANICAL = bool(cfg.get_value("gearbox", "mechanical", false))

func convert_speed(kmh: float) -> float:
	if SPEED_UNIT == "mph":
		return kmh * 0.621371
	return kmh

func get_unit_label() -> String:
	return Localization.translate(SPEED_UNIT)
