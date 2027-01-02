extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Centerback"
var country := "Japan"
var engine := "V6 3.5L"
var weight_kg := 1475
var zero_to_hundred_display := 5.9

func _ready():
	# GAMEPLAY STATS
	mass = 1475.0
	horsepower = 265
	max_rpm = 6600.0
	zero_to_hundred = 6.2
	top_speed_kmh = 250
	turn_speed = 2.75
	brake_strength = 13.0
	lateral_friction = 1.12
	transmission = "Front wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"

	# 2002 Maxima SE (6-speed manual)
	# Punchy VQ35DE V6 sport sedan with lighter FWD agility
	gear_count = 6
	gear_ratios = [
		3.15,  # 1st
		1.95,  # 2nd
		1.39,  # 3rd
		1.06,  # 4th
		0.81,  # 5th
		0.63   # 6th
	]

	shift_up_rpm = 6400
	shift_down_rpm = 2100

	apply_stats()
	print("Child READY loaded:", def_car_name)
