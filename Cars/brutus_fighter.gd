extends CarController

# 2004 Cadillac XLR: 4.6 L Northstar V8, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Fighter"
var country := "USA"
var engine := "V8 4.6L"
var weight_kg := 1653
var zero_to_hundred_display := 6.1

func _ready():
	# GAMEPLAY STATS
	mass = 1653.0
	horsepower = 320
	max_rpm = 6700.0
	idle_rpm = 650.0
	zero_to_hundred = 6.1
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"

	# Corvette bones under a sharp suit: flat and composed
	turn_speed = 2.56
	brake_strength = 13.2
	lateral_friction = 1.08

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [3.42, 2.21, 1.60, 1.00, 0.75]
	shift_up_rpm = 6400
	shift_down_rpm = 2300

	apply_stats()
