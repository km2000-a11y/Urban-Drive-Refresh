extends CarController

# 1995 Ford Contour SVT: 2.5 L V6, 5-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Eurocar"
var country := "USA"
var engine := "V6 2.5L"
var weight_kg := 1390
var zero_to_hundred_display := 7.5

func _ready():
	# GAMEPLAY STATS
	mass = 1390.0
	horsepower = 195
	max_rpm = 7000.0
	idle_rpm = 750.0
	zero_to_hundred = 7.5
	top_speed_kmh = 230

	transmission = "Front wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"

	# The sharpest of the slow ones: revs hard and turns in keenly
	turn_speed = 2.66
	brake_strength = 12.4
	lateral_friction = 1.07

	gear_count = 5
	gear_ratios = [3.42, 2.14, 1.45, 1.03, 0.77]
	shift_up_rpm = 6800
	shift_down_rpm = 2600

	apply_stats()
