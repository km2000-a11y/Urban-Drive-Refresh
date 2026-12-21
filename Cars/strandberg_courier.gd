extends CarController

# 2007 Volvo S40 D5: 2.4 L five-cylinder turbodiesel, 6-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Strandberg Courier"
var country := "Sweden"
var engine := "L5 2.4L Turbodiesel"
var weight_kg := 1450
var zero_to_hundred_display := 8.3

func _ready():
	# GAMEPLAY STATS
	mass = 1450.0
	horsepower = 177
	max_rpm = 4800.0
	idle_rpm = 750.0
	zero_to_hundred = 8.3
	top_speed_kmh = 225

	transmission = "Front wheel drive"
	has_turbo = true

	# Compact diesel sedan: big midrange shove, tidy handling
	turn_speed = 2.50
	brake_strength = 12.0
	lateral_friction = 1.02

	# 6-speed manual
	gear_count = 6
	gear_ratios = [
		3.38, # 1st
		1.94, # 2nd
		1.24, # 3rd
		0.89, # 4th
		0.71, # 5th
		0.59  # 6th
	]
	shift_up_rpm = 4400
	shift_down_rpm = 1600

	apply_stats()
