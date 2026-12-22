extends CarController

# 2003 Jaguar XK8 Convertible: 4.2 L AJ-V8, 6-speed ZF automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Falcon"
var country := "UK"
var engine := "V8 4.2L"
var weight_kg := 1760
var zero_to_hundred_display := 6.6

func _ready():
	# GAMEPLAY STATS
	mass = 1760.0
	horsepower = 294
	max_rpm = 6500.0
	idle_rpm = 650.0
	zero_to_hundred = 6.6
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"

	# Soft-top grand tourer: smooth and planted rather than sharp
	turn_speed = 2.40
	brake_strength = 12.5
	lateral_friction = 1.03

	# ZF 6HP26 6-speed automatic
	gear_count = 6
	gear_ratios = [
		4.17,  # 1st
		2.34,  # 2nd
		1.52,  # 3rd
		1.14,  # 4th
		0.87,  # 5th
		0.69   # 6th
	]
	shift_up_rpm = 6200
	shift_down_rpm = 1900

	apply_stats()
