extends CarController

# 2005 Jaguar XJ6 2.7 diesel (X350): 2.7 L twin-turbo V6 diesel, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Mocha"
var country := "UK"
var engine := "V6 2.7L Turbodiesel"
var weight_kg := 1659
var zero_to_hundred_display := 8.2

func _ready():
	# GAMEPLAY STATS — Refined British executive sedan
	mass = 1659.0
	horsepower = 207
	max_rpm = 4600.0
	idle_rpm = 700.0
	zero_to_hundred = 8.0
	top_speed_kmh = 225
	turn_speed = 2.40
	brake_strength = 11.2
	lateral_friction = 1.05
	transmission = "Rear wheel drive"
	has_turbo = true

	# Smooth luxury-sedan handling
	handling_type = "executive_sedan"

	# ZF 6-speed automatic
	gear_count = 6

	gear_ratios = [
		4.10,  # 1st
		2.50,  # 2nd
		1.65,  # 3rd
		1.20,  # 4th
		0.90,  # 5th
		0.72   # 6th
	]

	shift_up_rpm = 4300
	shift_down_rpm = 1500

	apply_stats()
	print("Child READY loaded:", def_car_name)
