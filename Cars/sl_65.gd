extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Overlord"
var country := "Germany"
var engine := "V8 5.4L Supercharged"
var weight_kg := 1835
var zero_to_hundred_display := 5.0

func _ready():
	# GAMEPLAY STATS
	mass = 1835.0
	horsepower = 476
	max_rpm = 6200.0

	zero_to_hundred = 4.7
	top_speed_kmh = 246

	turn_speed = 2.55
	brake_strength = 12.3
	lateral_friction = 1.01

	transmission = "Rear wheel drive"

	has_supercharger = true

	# 5-speed AMG automatic
	gear_count = 5

	gear_ratios = [
		3.59, # 1st
		2.19, # 2nd
		1.41, # 3rd
		1.00, # 4th
		0.83  # 5th
	]

	shift_up_rpm = 6000
	shift_down_rpm = 1700

	apply_stats()

	print("Child READY loaded:", def_car_name)
