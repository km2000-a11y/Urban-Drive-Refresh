extends CarController

# 2001 Mercedes-Benz CLK55 AMG (C208): 5.4 L V8, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Bogeyman"
var country := "Germany"
var engine := "V8 5.4L"
var weight_kg := 1545
var zero_to_hundred_display := 5.4

func _ready():
	# GAMEPLAY STATS
	mass = 1545.0
	horsepower = 342
	max_rpm = 6200.0
	idle_rpm = 650.0
	zero_to_hundred = 5.4
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"

	# Small coupe, big V8: strong brakes, tail follows the throttle
	turn_speed = 2.58
	brake_strength = 13.8
	lateral_friction = 1.05

	# 722.6 5-speed automatic
	gear_count = 5
	gear_ratios = [3.59, 2.19, 1.41, 1.00, 0.83]
	shift_up_rpm = 5800
	shift_down_rpm = 2300

	apply_stats()
