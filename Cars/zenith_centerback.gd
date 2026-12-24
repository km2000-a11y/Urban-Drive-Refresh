extends CarController

# 2003 Infiniti M45 (Y34): 4.5 L V8, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Centerback"
var country := "Japan"
var engine := "V8 4.5L"
var weight_kg := 1747
var zero_to_hundred_display := 6.2

func _ready():
	# GAMEPLAY STATS
	mass = 1747.0
	horsepower = 340
	max_rpm = 6600.0
	idle_rpm = 650.0
	zero_to_hundred = 6.2
	top_speed_kmh = 250

	transmission = "Rear wheel drive"

	# M45 figures under the Q45-shaped body: quick and eager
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
