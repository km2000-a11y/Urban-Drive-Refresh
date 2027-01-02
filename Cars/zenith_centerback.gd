extends CarController

# 2004 Infiniti G35: 3.5 L V6, 6-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Trumpet"
var country := "Japan"
var engine := "V6 3.5L"
var weight_kg := 1540
var zero_to_hundred_display := 6.3

func _ready():
	# GAMEPLAY STATS
	mass = 1540.0
	horsepower = 260
	max_rpm = 6600.0
	idle_rpm = 650.0
	zero_to_hundred = 6.1
	top_speed_kmh = 250

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Multi-link"

	# Compact rear-drive sports saloon: keen to turn, revs freely, tail can be steered on the throttle
	turn_speed = 2.68
	brake_strength = 13.2
	lateral_friction = 1.11

	# 6-speed manual
	gear_count = 6
	gear_ratios = [
		3.79, # 1st
		2.32, # 2nd
		1.62, # 3rd
		1.27, # 4th
		1.00, # 5th
		0.79  # 6th - overdrive
	]

	shift_up_rpm = 6300
	shift_down_rpm = 2200

	apply_stats()
