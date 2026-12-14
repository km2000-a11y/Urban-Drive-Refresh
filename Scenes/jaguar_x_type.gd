extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Siamese"
var country := "UK"
var engine := "I4 2.2L Turbo Diesel"
var weight_kg := 1530
var zero_to_hundred_display := 8.4

func _ready():
	# GAMEPLAY STATS — Compact diesel sports sedan

	mass = 1535.0
	horsepower = 155
	max_rpm = 4500.0
	zero_to_hundred = 8.4
	top_speed_kmh = 236
	turn_speed = 2.65
	brake_strength = 10.4
	lateral_friction = 1.08

	transmission = "Four wheel drive"

	# Stable AWD diesel character
	handling_type = "compact"

	# 6-speed manual
	gear_count = 6

	gear_ratios = [
		3.80, # 1st
		2.10, # 2nd
		1.40, # 3rd
		1.05, # 4th
		0.84, # 5th
		0.68  # 6th
	]

	shift_up_rpm = 4200
	shift_down_rpm = 1600

	apply_stats()

	print("Child READY loaded:", def_car_name)
