extends CarController

# 2003 Buick Regal GS: 3.8 L supercharged V6, 4-speed automatic, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Bodybuilder"
var country := "USA"
var engine := "V6 3.8L Supercharged"
var weight_kg := 1610
var zero_to_hundred_display := 6.9

func _ready():
	# GAMEPLAY STATS
	mass = 1610.0
	horsepower = 240
	max_rpm = 5800.0
	idle_rpm = 650.0
	zero_to_hundred = 6.7
	top_speed_kmh = 243

	transmission = "Front wheel drive"
	has_supercharger = true

	# Soft old saloon with a strong heart: big low-down shove through the front wheels, pushes wide
	turn_speed = 2.40
	brake_strength = 11.9
	lateral_friction = 1.03

	# 4-speed automatic
	gear_count = 4
	gear_ratios = [2.92, 1.57, 1.0, 0.7]
	shift_up_rpm = 5300
	shift_down_rpm = 1800

	apply_stats()
