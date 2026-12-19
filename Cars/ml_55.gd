extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Atrocity"
var country := "Germany"
var engine := "V8 5.4L"
var weight_kg := 2115
var zero_to_hundred_display := 6.3

func _ready():
	# GAMEPLAY STATS (2001 Mercedes-Benz ML55 AMG)
	mass = 2115.0
	horsepower = 347
	max_rpm = 6000.0

	zero_to_hundred = 6.3
	top_speed_kmh = 254

	turn_speed = 2.0
	brake_strength = 11.0
	lateral_friction = 0.99

	transmission = "Four wheel drive"

	# 5-speed automatic (722.6)
	gear_count = 5

	gear_ratios = [
		3.59, # 1st
		2.19, # 2nd
		1.41, # 3rd
		1.00, # 4th
		0.83  # 5th
	]

	shift_up_rpm = 5800
	shift_down_rpm = 1800

	apply_stats()

	print("Child READY loaded:", def_car_name)
