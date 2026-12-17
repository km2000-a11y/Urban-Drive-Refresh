extends CarController

# 2003 Infiniti Q45 (F50): 4.5 L V8, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Centerback"
var country := "Japan"
var engine := "V8 4.5L"
var weight_kg := 1800
var zero_to_hundred_display := 6.0

func _ready():
	# GAMEPLAY STATS
	mass = 1800.0
	horsepower = 340
	max_rpm = 6600.0
	idle_rpm = 650.0

	zero_to_hundred = 6.2
	top_speed_kmh = 262

	transmission = "Rear wheel drive"

	# Big luxury sedan, a little sharper than the '97 Diplomat
	turn_speed = 2.45
	brake_strength = 12.5
	lateral_friction = 1.08

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [
		3.30, # 1st
		2.00, # 2nd
		1.38, # 3rd
		1.00, # 4th
		0.76  # 5th - overdrive
	]

	shift_up_rpm = 6300
	shift_down_rpm = 2200

	apply_stats()
