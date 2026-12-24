extends CarController

# 2004 Ford Mondeo ST220 Estate: 3.0 L V6, 6-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Picador"
var country := "USA"
var engine := "V6 3.0L"
var weight_kg := 1540
var zero_to_hundred_display := 7.7

func _ready():
	# GAMEPLAY STATS
	mass = 1540.0
	horsepower = 226
	max_rpm = 6900.0
	idle_rpm = 800.0
	zero_to_hundred = 7.7
	top_speed_kmh = 241

	transmission = "Front wheel drive"

	# The sharpest front end here: quick steering, likes to be revved
	turn_speed = 2.62
	brake_strength = 12.6
	lateral_friction = 1.05

	gear_count = 6
	gear_ratios = [3.42, 2.14, 1.45, 1.03, 0.81, 0.66]
	shift_up_rpm = 6500
	shift_down_rpm = 3400

	apply_stats()
