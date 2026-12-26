extends CarController

# 2006 Infiniti M35 (Y50): 3.5 L V6, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Centerback"
var country := "Japan"
var engine := "V6 3.5L"
var weight_kg := 1745
var zero_to_hundred_display := 6.4

func _ready():
	# GAMEPLAY STATS
	mass = 1745.0
	horsepower = 280
	max_rpm = 6600.0
	idle_rpm = 650.0
	zero_to_hundred = 6.4
	top_speed_kmh = 246

	transmission = "Rear wheel drive"

	# M35 figures under the Q45-shaped body: smooth and balanced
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
