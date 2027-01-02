extends CarController

# 1994 BMW 850Ci: 5.4 L V12, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Eisenach Batwing"
var country := "Germany"
var engine := "V12 5.4L"
var weight_kg := 1855
var zero_to_hundred_display := 6.1

func _ready():
	# GAMEPLAY STATS
	mass = 1855.0
	horsepower = 326
	max_rpm = 6200.0
	idle_rpm = 650.0
	zero_to_hundred = 6.1
	top_speed_kmh = 262

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "Multi-link"

	# Heavy, smooth and very stable: made for fast bends, not tight ones
	turn_speed = 2.44
	brake_strength = 13.4
	lateral_friction = 1.10

	gear_count = 5
	gear_ratios = [3.55, 2.24, 1.55, 1.00, 0.79]
	shift_up_rpm = 5900
	shift_down_rpm = 1900

	apply_stats()
