extends CarController

# 2007 Chevrolet Trailblazer SS: 6.0 L LS2 V8, 4-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Mammoth"
var country := "USA"
var engine := "V8 6.0L"
var weight_kg := 2040
var zero_to_hundred_display := 6.3   # 0-60 mph in about 5.7 s

func _ready():
	# GAMEPLAY STATS
	mass = 2040.0
	horsepower = 395
	max_rpm = 6000.0
	zero_to_hundred = 6.3   # in-game launch is a bit quicker than this number
	top_speed_kmh = 230
	turn_speed = 1.95
	brake_strength = 10.8
	lateral_friction = 0.98
	transmission = "Rear wheel drive"

	# Tall, heavy sport SUV
	handling_type = "balanced"

	# 4L70E 4-speed automatic
	gear_count = 4
	gear_ratios = [
		3.06,  # 1st
		1.63,  # 2nd
		1.00,  # 3rd
		0.70   # 4th - overdrive
	]
	shift_up_rpm = 5800
	shift_down_rpm = 2000

	apply_stats()
