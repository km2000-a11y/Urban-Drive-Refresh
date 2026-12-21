extends CarController

# 2001 Honda Civic Type R (EP3): 2.0 L i-VTEC four, 6-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Tsubasa Raiden"
var country := "Japan"
var engine := "L4 2.0L"
var weight_kg := 1204
var zero_to_hundred_display := 6.8

func _ready():
	# GAMEPLAY STATS
	mass = 1204.0
	horsepower = 197
	max_rpm = 8400.0
	idle_rpm = 900.0
	zero_to_hundred = 6.8
	top_speed_kmh = 235

	transmission = "Front wheel drive"

	# Light hot hatch: screaming VTEC, keen front end
	turn_speed = 2.85
	brake_strength = 12.2
	lateral_friction = 1.06

	# 6-speed manual
	gear_count = 6
	gear_ratios = [
		3.27, # 1st
		2.13, # 2nd
		1.52, # 3rd
		1.15, # 4th
		0.92, # 5th
		0.74  # 6th
	]
	shift_up_rpm = 8200
	shift_down_rpm = 4500

	apply_stats()
