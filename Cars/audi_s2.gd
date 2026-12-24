extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "S2 Coupe"
var country := "Germany"
var engine := "I5 2.2L Turbo"
var weight_kg := 1450
var zero_to_hundred_display := 5.90

func _ready():
	# GAMEPLAY STATS
	mass = 1450.0
	horsepower = 230
	max_rpm = 6800.0
	zero_to_hundred = 5.9
	top_speed_kmh = 246
	turn_speed = 2.55
	brake_strength = 12.6
	lateral_friction = 1.12    # four-wheel drive: planted
	transmission = "Four wheel drive"
	engine_type = EngineType.I5_TURBO

	# 6-speed manual
	gear_count = 6
	gear_ratios = [
		3.50,  # 1st
		2.08,  # 2nd
		1.43,  # 3rd
		1.13,  # 4th
		0.91,  # 5th
		0.75   # 6th
	]
	shift_up_rpm = 6400
	shift_down_rpm = 2600

	apply_stats()
	print("Child READY loaded:", def_car_name)
