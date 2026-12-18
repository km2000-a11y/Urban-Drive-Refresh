extends CarController

# 2003 Ford Thunderbird: 3.9 L V8, 5-speed automatic, rear-wheel drive, two-seat roadster.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Stormbird"
var country := "USA"
var engine := "V8 3.9L"
var weight_kg := 1717
var zero_to_hundred_display := 6.9   # 0-60 mph in about 6.6 s

func _ready():
	# GAMEPLAY STATS
	mass = 1717.0
	horsepower = 280
	max_rpm = 6500.0
	idle_rpm = 650.0
	zero_to_hundred = 6.5   # in-game launch is a bit quicker than this number
	top_speed_kmh = 250

	transmission = "Rear wheel drive"

	# Soft, comfortable boulevard roadster
	handling_type = "balanced"
	turn_speed = 2.50
	brake_strength = 12.0
	lateral_friction = 1.05

	# 5R55 5-speed automatic
	gear_count = 5
	gear_ratios = [
		3.25, # 1st
		2.44, # 2nd
		1.55, # 3rd
		1.00, # 4th
		0.75  # 5th - overdrive
	]
	shift_up_rpm = 6200
	shift_down_rpm = 2400

	apply_stats()
