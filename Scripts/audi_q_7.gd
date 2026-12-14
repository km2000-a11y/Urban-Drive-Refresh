extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Colosso"
var country := "Sweden"
var engine := "V8 4.4L"
var weight_kg := 2175
var zero_to_hundred_display := 7.30

func _ready():

	# GAMEPLAY STATS
	mass = 2175.0
	horsepower = 311
	max_rpm = 6500.0
	zero_to_hundred = 7.8
	top_speed_kmh = 219

	turn_speed = 1.95
	brake_strength = 15.0
	lateral_friction = 1.08

	transmission = "Four wheel drive"

	# XC90 V8 automatic gearing
	gear_count = 6

	gear_ratios = [
		4.15, # 1st
		2.37, # 2nd
		1.56, # 3rd
		1.16, # 4th
		0.86, # 5th
		0.69  # 6th
	]

	shift_up_rpm = 6200
	shift_down_rpm = 1800

	is_diesel = false

	# APPLY STATS + HANDLING
	apply_stats()

	print("Child READY loaded:", def_car_name)
