extends CarController

# 2012 Infiniti QX56 (Z62): 5.6 L VK56VD V8, 7-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Panther"
var country := "Japan"
var engine := "V8 5.6L"
var weight_kg := 2650
var zero_to_hundred_display := 6.2

func _ready():
	# GAMEPLAY STATS
	mass = 2650.0
	horsepower = 400
	max_rpm = 6200.0
	idle_rpm = 650.0
	zero_to_hundred = 6.2
	top_speed_kmh = 243   # electronically limited

	transmission = "Four wheel drive"

	# Full-size luxury SUV on 22s: strong V8, slow to turn and slow to stop
	turn_speed = 2.00
	brake_strength = 10.5
	lateral_friction = 0.92

	# 7-speed automatic
	gear_count = 7
	gear_ratios = [
		4.78, # 1st
		3.10, # 2nd
		1.98, # 3rd
		1.37, # 4th
		1.00, # 5th
		0.87, # 6th
		0.78  # 7th
	]
	shift_up_rpm = 5700
	shift_down_rpm = 2100

	apply_stats()
