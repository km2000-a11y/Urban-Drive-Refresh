extends CarController

# 2003 MG ZT 260: 4.6 L Ford V8, 5-speed manual, rear-wheel drive (converted from the FWD Rover 75).

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Greyhound"
var country := "UK"
var engine := "V8 4.6L"
var weight_kg := 1640
var zero_to_hundred_display := 6.2

func _ready():
	# GAMEPLAY STATS
	mass = 1640.0
	horsepower = 256
	max_rpm = 6000.0
	idle_rpm = 700.0
	zero_to_hundred = 5.8
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"

	# Sleeper V8 saloon: lazy torque, a tail that steps out when provoked
	turn_speed = 2.50
	brake_strength = 11.8
	lateral_friction = 1.01

	# 5-speed manual
	gear_count = 5
	gear_ratios = [
		3.37, # 1st
		1.99, # 2nd
		1.33, # 3rd
		1.00, # 4th
		0.68  # 5th
	]
	shift_up_rpm = 5800
	shift_down_rpm = 2200

	apply_stats()
