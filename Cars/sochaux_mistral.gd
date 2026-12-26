extends CarController

# 2006 Peugeot 607 2.7 HDi: 2.7 L twin-turbo V6 diesel, 6-speed automatic, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Sochaux Mistral"
var country := "France"
var engine := "V6 2.7L Turbodiesel"
var weight_kg := 1795
var zero_to_hundred_display := 8.7

func _ready():
	# GAMEPLAY STATS
	mass = 1795.0
	horsepower = 204
	max_rpm = 4600.0
	idle_rpm = 700.0
	zero_to_hundred = 8.0
	top_speed_kmh = 230

	transmission = "Front wheel drive"
	
	has_turbo = true

	# Big soft French saloon: comfortable, a lot of midrange shove, leans in corners
	turn_speed = 2.30
	brake_strength = 12.0
	lateral_friction = 1.02

	# Aisin 6-speed automatic
	gear_count = 6
	gear_ratios = [
		4.15, # 1st
		2.37, # 2nd
		1.56, # 3rd
		1.16, # 4th
		0.86, # 5th
		0.69  # 6th
	]
	shift_up_rpm = 4300
	shift_down_rpm = 1500

	apply_stats()
