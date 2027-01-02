extends CarController

# 2001 Saab 9-3 Viggen: 2.3 L turbo four, 5-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Strandberg Fastback"
var country := "Sweden"
var engine := "L4 2.3L Turbo"
var weight_kg := 1435
var zero_to_hundred_display := 6.8

func _ready():
	# GAMEPLAY STATS
	mass = 1435.0
	horsepower = 230
	max_rpm = 6200.0
	idle_rpm = 800.0
	zero_to_hundred = 6.8
	top_speed_kmh = 250

	transmission = "Front wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"
	has_turbo = true

	# Fast, torque-steery turbo hatch: big mid-range shove, front end works hard
	turn_speed = 2.55
	brake_strength = 11.8
	lateral_friction = 1.00

	# 5-speed manual
	gear_count = 5
	gear_ratios = [
		3.38, # 1st
		1.76, # 2nd
		1.18, # 3rd
		0.89, # 4th
		0.70  # 5th
	]
	shift_up_rpm = 5900
	shift_down_rpm = 2800

	apply_stats()
