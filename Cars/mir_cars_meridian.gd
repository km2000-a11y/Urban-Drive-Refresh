extends CarController

# 2008 Lincoln MKZ: 3.5 L Duratec V6, 6-speed automatic, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Mir Cars Meridian"
var country := "USA"
var engine := "V6 3.5L"
var weight_kg := 1610
var zero_to_hundred_display := 7.0   # 0-60 mph in about 6.7 s

func _ready():
	# GAMEPLAY STATS
	mass = 1610.0
	horsepower = 263
	max_rpm = 6500.0
	idle_rpm = 700.0
	zero_to_hundred = 6.9
	top_speed_kmh = 252

	transmission = "Front wheel drive"

	# Quiet near-luxury saloon: smooth, a bit soft, safe understeer
	turn_speed = 2.35
	brake_strength = 12.5
	lateral_friction = 1.04

	# 6F50 6-speed automatic
	gear_count = 6
	gear_ratios = [
		4.48, # 1st
		2.87, # 2nd
		1.84, # 3rd
		1.41, # 4th
		1.00, # 5th
		0.74  # 6th
	]
	shift_up_rpm = 6300
	shift_down_rpm = 2400

	apply_stats()
