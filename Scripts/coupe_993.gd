extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "993 Coupe"
var country := "Germany"
var engine := "F6 3.6L"
var weight_kg := 1370
var zero_to_hundred_display := 5.50

func _ready():
	# GAMEPLAY STATS
	mass = 1370.0
	horsepower = 272
	max_rpm = 6800.0
	zero_to_hundred = 5.5
	top_speed_kmh = 278
	turn_speed = 2.85          # short wheelbase: quick to rotate
	brake_strength = 13.5
	lateral_friction = 1.02    # engine out back: a little lively at the limit
	transmission = "Rear wheel drive"
	engine_type = EngineType.I6_NA   # closest sound to a flat six

	# 6-speed manual
	gear_count = 6
	gear_ratios = [
		3.82,  # 1st
		2.20,  # 2nd
		1.52,  # 3rd
		1.22,  # 4th
		1.02,  # 5th
		0.84   # 6th
	]
	shift_up_rpm = 6500
	shift_down_rpm = 3000

	apply_stats()
	print("Child READY loaded:", def_car_name)
