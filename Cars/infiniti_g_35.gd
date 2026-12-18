extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Touring"
var country := "Japan"
var engine := "V6 3.7L"
var weight_kg := 1780
var zero_to_hundred_display := 5.6

func _ready():

	# GAMEPLAY STATS — Japanese luxury performance convertible
	mass = 1780.0
	horsepower = 328
	max_rpm = 7500.0
	zero_to_hundred = 5.8
	top_speed_kmh = 257

	turn_speed = 2.60
	brake_strength = 11.0
	lateral_friction = 1.08

	transmission = "Rear wheel drive"

	# Fastest Executive-class car
	handling_type = "executive_sedan"

	# 7-speed automatic
	gear_count = 7
	gear_ratios = [
		4.92, # 1st
		3.19, # 2nd
		2.04, # 3rd
		1.41, # 4th
		1.00, # 5th
		0.86, # 6th
		0.77  # 7th
	]

	shift_up_rpm = 7400
	shift_down_rpm = 2800

	apply_stats()

	print("Child READY loaded:", def_car_name)
