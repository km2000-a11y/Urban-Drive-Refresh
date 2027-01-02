extends CarController

# 2011 Ford Taurus SHO: 3.5 L EcoBoost twin-turbo V6, 6-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Matador II"
var country := "USA"
var engine := "V6 3.5L Twin-Turbo"
var weight_kg := 1980
var zero_to_hundred_display := 5.6

func _ready():
	# GAMEPLAY STATS
	mass = 1980.0
	horsepower = 365
	max_rpm = 6500.0
	idle_rpm = 700.0
	zero_to_hundred = 5.6
	top_speed_kmh = 265   # electronically limited (155 mph)

	transmission = "Four wheel drive"
	gearbox = "Automatic"
	suspension = "MacPherson"
	has_turbo = true

	# Big, heavy sedan: planted, not nimble
	turn_speed = 2.25
	brake_strength = 12.0
	lateral_friction = 1.03

	# 6-speed automatic (6F55)
	gear_count = 6
	gear_ratios = [
		4.48, # 1st
		2.87, # 2nd
		1.84, # 3rd
		1.41, # 4th
		1.00, # 5th
		0.74  # 6th
	]
	shift_up_rpm = 6300
	shift_down_rpm = 2200

	apply_stats()
