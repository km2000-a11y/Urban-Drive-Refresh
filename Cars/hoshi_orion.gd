extends CarController

# 2004 Subaru Legacy GT (BL): 2.0 L twin-scroll turbo flat-four, 5-speed manual, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Hoshi Orion"
var country := "Japan"
var engine := "H4 2.0L Turbo"
var weight_kg := 1430
var zero_to_hundred_display := 5.9

func _ready():
	# GAMEPLAY STATS
	mass = 1430.0
	horsepower = 276
	max_rpm = 7000.0
	idle_rpm = 750.0
	zero_to_hundred = 5.9
	top_speed_kmh = 240

	transmission = "Four wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"
	has_turbo = true

	# Light, balanced 4WD sedan: sure-footed and eager
	turn_speed = 2.60
	brake_strength = 12.5
	lateral_friction = 1.07

	# 5-speed manual
	gear_count = 5
	gear_ratios = [
		3.45, # 1st
		1.95, # 2nd
		1.37, # 3rd
		0.97, # 4th
		0.74  # 5th
	]
	shift_up_rpm = 6800
	shift_down_rpm = 2600

	apply_stats()
