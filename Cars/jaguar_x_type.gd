extends CarController

# 2003 Jaguar X-Type Estate 3.0: 3.0 L V6, 5-speed manual, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Siamese"
var country := "UK"
var engine := "V6 3.0L"
var weight_kg := 1665
var zero_to_hundred_display := 7.1

func _ready():
	# GAMEPLAY STATS — Compact V6 estate

	mass = 1665.0
	horsepower = 231
	max_rpm = 6800.0
	zero_to_hundred = 7.0
	top_speed_kmh = 231
	turn_speed = 2.58
	brake_strength = 11.6
	lateral_friction = 1.08

	transmission = "Four wheel drive"

	# Sure-footed four-wheel drive V6
	handling_type = "compact"

	# 5-speed manual
	gear_count = 5

	gear_ratios = [
		3.42, # 1st
		2.14, # 2nd
		1.45, # 3rd
		1.03, # 4th
		0.77  # 5th
	]

	shift_up_rpm = 6400
	shift_down_rpm = 2300

	apply_stats()

	print("Child READY loaded:", def_car_name)
