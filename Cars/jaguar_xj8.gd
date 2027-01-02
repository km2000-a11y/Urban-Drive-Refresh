extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Diplomat"
var country := "Japan"
var engine := "V8 4.5L"
var weight_kg := 1850
var zero_to_hundred_display := 5.8

func _ready():
	# GAMEPLAY STATS
	mass = 1775.0
	horsepower = 266
	max_rpm = 6500.0
	idle_rpm = 650.0

	zero_to_hundred = 7.3
	top_speed_kmh = 240
	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "MacPherson"

	# Luxury performance sedan
	turn_speed = 2.35
	brake_strength = 12.0
	lateral_friction = 1.10

	# 5-speed automatic
	gear_count = 4

	gear_ratios = [
		2.78, # 1st
		1.54, # 2nd
		1.00, # 3rd
		0.69  # 4th
	]

	shift_up_rpm = 6200
	shift_down_rpm = 2100

	apply_stats()
	print("Child READY loaded:", def_car_name)
