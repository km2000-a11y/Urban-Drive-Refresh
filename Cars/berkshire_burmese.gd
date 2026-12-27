extends CarController

# 2010 Jaguar XJ 5.0 (X351): 5.0 L V8 without a supercharger, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Burmese"
var country := "UK"
var engine := "V8 5.0L"
var weight_kg := 1755
var zero_to_hundred_display := 5.7

func _ready():
	# GAMEPLAY STATS
	mass = 1755.0
	horsepower = 385
	max_rpm = 6800.0
	idle_rpm = 650.0
	zero_to_hundred = 5.7
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"

	# Light aluminium limousine: quick and supple, more agile than its length suggests
	turn_speed = 2.46
	brake_strength = 13.0
	lateral_friction = 1.06

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [4.17, 2.34, 1.52, 1.14, 0.87, 0.69]
	shift_up_rpm = 6400
	shift_down_rpm = 2300

	apply_stats()
