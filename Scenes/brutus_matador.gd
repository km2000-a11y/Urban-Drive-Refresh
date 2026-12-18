extends CarController

# 1997 Ford Taurus SHO: 3.4 L V8, 4-speed automatic, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Matador"
var country := "USA"
var engine := "V8 3.4L"
var weight_kg := 1590
var zero_to_hundred_display := 6.6   # 0-60 mph in 6.4 s

func _ready():
	# GAMEPLAY STATS
	mass = 1590.0
	horsepower = 235
	max_rpm = 7000.0
	idle_rpm = 700.0
	zero_to_hundred = 6.4   # in-game launch is a bit quicker than this number: 7.1 gives 0-60 mph in ~6.4 s
	top_speed_kmh = 250

	transmission = "Front wheel drive"

	# Soft family-sedan chassis with a sports engine
	turn_speed = 2.40
	brake_strength = 12.0
	lateral_friction = 1.05

	# 4-speed automatic
	gear_count = 5
	gear_ratios = [
		3.21, # 1st
		2.09, # 2nd
		1.38, # 3rd
		1.02, # 4th
		0.74  # 5th - overdrive (effective ratio)
	]
	shift_up_rpm = 6800
	shift_down_rpm = 2500

	apply_stats()
