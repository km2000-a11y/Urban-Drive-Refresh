extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Stingray"
var country := "Japan"
var engine := "V8 5.6L"
var weight_kg := 1880
var zero_to_hundred_display := 4.70

func _ready():
	# GAMEPLAY STATS
	mass = 1880.0
	horsepower = 420
	max_rpm = 7000.0
	zero_to_hundred = 5.1
	top_speed_kmh = 265
	turn_speed = 2.65
	brake_strength = 12.6
	lateral_friction = 1.08
	transmission = "Rear wheel drive"

	# Infiniti M56-style handling
	# Big V8 executive sedan with surprising pace and stable high-speed cruising
	gear_count = 7
	gear_ratios = [
		4.37,  # 1st - strong launch
		2.37,  # 2nd
		1.52,  # 3rd
		1.15,  # 4th
		0.85,  # 5th
		0.77,  # 6th
		0.63   # 7th - long top gear for autobahn speeds
	]

	shift_up_rpm = 6800
	shift_down_rpm = 2200

	apply_stats()
	print("Child READY loaded:", def_car_name)
