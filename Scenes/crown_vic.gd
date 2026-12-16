extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Thunder SVT"
var country := "USA"
var engine := "V8 5.4L Supercharged"
var weight_kg := 2130
var zero_to_hundred_display := 5.6

func _ready():
	# GAMEPLAY STATS
	mass = 2130.0
	horsepower = 380
	max_rpm = 5500.0
	zero_to_hundred = 5.0
	top_speed_kmh = 243
	turn_speed = 1.9
	brake_strength = 10.5
	lateral_friction = 0.98
	transmission = "Rear wheel drive"

	# DRIVETRAIN & GEARS
	gear_count = 4

	gear_ratios = [
		2.71,  # 1st
		1.54,  # 2nd
		1.00,  # 3rd
		0.70   # 4th
	]

	shift_up_rpm = 5200
	shift_down_rpm = 1700

	apply_stats()
	print("Child READY loaded:", def_car_name)
