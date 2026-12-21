extends CarController

# 2007 BMW 650i Convertible (E64): 4.8 L V8, 6-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Eisenach Lynx"
var country := "Germany"
var engine := "V8 4.8L"
var weight_kg := 1850
var zero_to_hundred_display := 5.6

func _ready():
	# GAMEPLAY STATS
	mass = 1850.0
	horsepower = 360
	max_rpm = 6500.0
	idle_rpm = 700.0
	zero_to_hundred = 5.6
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"

	# Big grand-touring convertible: planted, smooth, rear-driven
	turn_speed = 2.45
	brake_strength = 13.0
	lateral_friction = 1.04

	# 6-speed manual
	gear_count = 6
	gear_ratios = [
		4.06, # 1st
		2.40, # 2nd
		1.58, # 3rd
		1.19, # 4th
		1.00, # 5th
		0.87  # 6th
	]
	shift_up_rpm = 6300
	shift_down_rpm = 2200

	apply_stats()
