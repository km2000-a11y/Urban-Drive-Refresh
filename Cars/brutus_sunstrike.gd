extends CarController

# 2007 Pontiac Solstice GXP: 2.0 L direct-injected turbo I4, 5-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Sunstrike"
var country := "USA"
var engine := "L4 2.0L Turbo"
var weight_kg := 1340
var zero_to_hundred_display := 5.6

func _ready():
	# GAMEPLAY STATS
	mass = 1340.0
	horsepower = 260
	max_rpm = 6500.0
	idle_rpm = 750.0
	zero_to_hundred = 5.6
	top_speed_kmh = 242

	transmission = "Rear wheel drive"
	has_turbo = true

	# Short, wide roadster: darty turn-in, lively tail
	turn_speed = 2.75
	brake_strength = 12.5
	lateral_friction = 1.07

	# 5-speed manual (Aisin AR5)
	gear_count = 5
	gear_ratios = [
		3.75, # 1st
		2.26, # 2nd
		1.51, # 3rd
		1.00, # 4th
		0.84  # 5th
	]
	shift_up_rpm = 6300
	shift_down_rpm = 2400

	apply_stats()
