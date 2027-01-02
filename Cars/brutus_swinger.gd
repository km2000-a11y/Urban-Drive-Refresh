extends CarController

# 2001 Chevrolet Camaro Z28: 5.7 L LS1 V8, 6-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Swinger"
var country := "USA"
var engine := "V8 5.7L"
var weight_kg := 1530
var zero_to_hundred_display := 5.5

func _ready():
	# GAMEPLAY STATS
	mass = 1530.0
	horsepower = 310
	max_rpm = 6000.0
	idle_rpm = 700.0
	zero_to_hundred = 5.2
	top_speed_kmh = 255

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Solid axle"

	# Low, wide pony car on a live axle: grips well, slides happily
	turn_speed = 2.55
	brake_strength = 12.6
	lateral_friction = 1.05

	gear_count = 6
	gear_ratios = [2.66, 1.78, 1.30, 1.00, 0.74, 0.50]
	shift_up_rpm = 5700
	shift_down_rpm = 1900

	apply_stats()
