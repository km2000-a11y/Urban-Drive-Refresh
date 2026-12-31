extends CarController

# 2004 Ford Mustang SVT Cobra: 4.6 L supercharged V8, 6-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Supreme"
var country := "USA"
var engine := "V8 4.6L Supercharged"
var weight_kg := 1665
var zero_to_hundred_display := 4.9

func _ready():
	# GAMEPLAY STATS
	mass = 1665.0
	horsepower = 390
	max_rpm = 6500.0
	idle_rpm = 750.0
	zero_to_hundred = 4.9
	top_speed_kmh = 260   # limited to 250 when new

	transmission = "Rear wheel drive"
	has_supercharger = true

	# Blown pony car with independent rear suspension: calmer than it sounds
	turn_speed = 2.58
	brake_strength = 13.2
	lateral_friction = 1.06

	gear_count = 6
	gear_ratios = [2.66, 1.78, 1.30, 1.00, 0.80, 0.63]
	shift_up_rpm = 6200
	shift_down_rpm = 2300

	apply_stats()
