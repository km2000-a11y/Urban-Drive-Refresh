extends CarController

# 2004 Ford F-150 SuperCrew (11th generation): 5.4 L Triton V8, 4-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Haymaker"
var country := "USA"
var engine := "V8 5.4L"
var weight_kg := 2530
var zero_to_hundred_display := 9.4

func _ready():
	# GAMEPLAY STATS
	mass = 2530.0
	horsepower = 300
	max_rpm = 5400.0
	idle_rpm = 650.0
	zero_to_hundred = 7.5
	top_speed_kmh = 233   # electronically limited

	transmission = "Four wheel drive"

	# Full-size pickup: torque everywhere, light tail, slow to turn
	turn_speed = 1.90
	brake_strength = 10.0
	lateral_friction = 0.90

	# 4R75E 4-speed automatic
	gear_count = 4
	gear_ratios = [2.84, 1.55, 1.00, 0.70]
	shift_up_rpm = 5000
	shift_down_rpm = 1900

	apply_stats()
