extends CarController

# 2008 Pontiac Grand Prix GXP body on 2007 Buick LaCrosse Super specs: 5.3 L LS4 V8, 4-speed automatic, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Dragster"
var country := "USA"
var engine := "V8 5.3L"
var weight_kg := 1660
var zero_to_hundred_display := 6.2

func _ready():
	# GAMEPLAY STATS
	mass = 1660.0
	horsepower = 305
	max_rpm = 6000.0
	idle_rpm = 650.0
	zero_to_hundred = 5.8
	top_speed_kmh = 253
	transmission = "Front wheel drive"

	# Big, soft V8 sleeper sedan: torque steer, stable, not nimble
	turn_speed = 2.30
	brake_strength = 11.8
	lateral_friction = 1.00

	# 4-speed automatic (4T65E-HD)
	gear_count = 4
	gear_ratios = [
		2.92, # 1st
		1.57, # 2nd
		1.00, # 3rd
		0.71  # 4th
	]
	shift_up_rpm = 5800
	shift_down_rpm = 1800

	apply_stats()
