extends CarController

# 1993 Porsche 928 GTS: 5.4 L V8, 5-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Touring"
var country := "Germany"
var engine := "V8 5.4L"
var weight_kg := 1620
var zero_to_hundred_display := 5.7

func _ready():
	# GAMEPLAY STATS
	mass = 1620.0
	horsepower = 345
	max_rpm = 6600.0
	idle_rpm = 650.0
	zero_to_hundred = 5.7
	top_speed_kmh = 275

	transmission = "Rear wheel drive"

	# Transaxle grand tourer: even weight, planted at speed
	turn_speed = 2.62
	brake_strength = 14.0
	lateral_friction = 1.10

	# 5-speed manual
	gear_count = 5
	gear_ratios = [3.77, 2.51, 1.79, 1.35, 1.00]
	shift_up_rpm = 6200
	shift_down_rpm = 2300

	apply_stats()
