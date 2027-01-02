extends CarController

# 2003 Saab 9-5 Aero: 2.3 L turbo four, 5-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Strandberg Turbo"
var country := "Sweden"
var engine := "L4 2.3L Turbo"
var weight_kg := 1560
var zero_to_hundred_display := 6.9

func _ready():
	# GAMEPLAY STATS
	mass = 1560.0
	horsepower = 250
	max_rpm = 6200.0
	idle_rpm = 800.0
	zero_to_hundred = 6.9
	top_speed_kmh = 250

	transmission = "Front wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"
	has_turbo = true

	# Big-hearted turbo saloon: a long shove in every gear, and it pulls wide if you ask for too much
	turn_speed = 2.42
	brake_strength = 12.6
	lateral_friction = 1.03

	gear_count = 5
	gear_ratios = [3.38, 1.76, 1.12, 0.89, 0.66]
	shift_up_rpm = 5900
	shift_down_rpm = 2300

	apply_stats()
