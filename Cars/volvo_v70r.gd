extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Miami"
var country := "United States"
var engine := "V8 4.6L"
var weight_kg := 1810
var zero_to_hundred_display := 6.2

func _ready():

	# GAMEPLAY STATS
	mass = 1810.0
	horsepower = 300
	max_rpm = 6400.0

	zero_to_hundred = 6.7
	top_speed_kmh = 250

	turn_speed = 2.20
	brake_strength = 12.3
	lateral_friction = 1.02

	transmission = "Front wheel drive"
	gearbox = "Automatic"
	suspension = "MacPherson"

	# Northstar V8 + automatic gearbox
	gear_count = 4

	gear_ratios = [
		2.96, # 1st
		1.63, # 2nd
		1.00, # 3rd
		0.68  # 4th
	]

	shift_up_rpm = 6100
	shift_down_rpm = 1800

	has_turbo = false
	is_diesel = false

	apply_stats()

	print("Child READY loaded:", def_car_name)
