extends CarController

# 2002 Mercedes-Benz CLK500 coupe (C209): 5.0 L V8, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Vesper"
var country := "Germany"
var engine := "V8 5.0L"
var weight_kg := 1570
var zero_to_hundred_display := 5.7

func _ready():
	# GAMEPLAY STATS
	mass = 1570.0
	horsepower = 306
	max_rpm = 6000.0
	idle_rpm = 650.0
	zero_to_hundred = 5.7
	top_speed_kmh = 256   # electronically limited

	transmission = "Rear wheel drive"

	# Refined V8 coupe: smooth and stable rather than twitchy
	turn_speed = 2.55
	brake_strength = 12.8
	lateral_friction = 1.03

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [
		3.59, # 1st
		2.19, # 2nd
		1.41, # 3rd
		1.00, # 4th
		0.83  # 5th
	]
	shift_up_rpm = 5800
	shift_down_rpm = 2000

	apply_stats()
