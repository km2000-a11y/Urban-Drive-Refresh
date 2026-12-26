extends CarController

# 2005 Jaguar S-Type 2.7d Executive: 2.7 L twin-turbo V6 diesel, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Blunt"
var country := "UK"
var engine := "V6 2.7L Turbodiesel"
var weight_kg := 1722
var zero_to_hundred_display := 8.0

func _ready():
	# GAMEPLAY STATS
	mass = 1722.0
	horsepower = 207
	max_rpm = 4600.0
	idle_rpm = 700.0
	zero_to_hundred = 7.5
	top_speed_kmh = 240
	turn_speed = 2.40
	brake_strength = 11.8
	lateral_friction = 1.03
	transmission = "Rear wheel drive"

	# Comfortable executive diesel: strong midrange, relaxed in corners
	handling_type = "balanced"

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [
		4.17,  # 1st
		2.34,  # 2nd
		1.52,  # 3rd
		1.14,  # 4th
		0.87,  # 5th
		0.69   # 6th
	]
	has_turbo = true
	
	shift_up_rpm = 4300
	shift_down_rpm = 1500

	apply_stats()
	print("Child READY loaded:", def_car_name)
