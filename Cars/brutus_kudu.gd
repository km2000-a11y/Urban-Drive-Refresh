extends CarController

# 1995 Chevrolet Impala SS: 5.7 L LT1 V8, 4-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Kudu"
var country := "USA"
var engine := "V8 5.7L"
var weight_kg := 1832
var zero_to_hundred_display := 7.3

func _ready():
	# GAMEPLAY STATS
	mass = 1832.0
	horsepower = 260
	max_rpm = 5500.0
	idle_rpm = 650.0
	zero_to_hundred = 6.6
	top_speed_kmh = 247

	transmission = "Rear wheel drive"

	# Police-chassis sedan: long, low and happy to swing its tail
	turn_speed = 2.16
	brake_strength = 11.4
	lateral_friction = 1.00

	# 4L60-E 4-speed automatic
	gear_count = 4
	gear_ratios = [3.06, 1.63, 1.00, 0.70]
	shift_up_rpm = 5100
	shift_down_rpm = 1900

	apply_stats()
