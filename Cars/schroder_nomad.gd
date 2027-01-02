extends CarController

# 2002 Volkswagen Touareg V10 TDI: 5.0 L twin-turbo V10 diesel, 6-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Adventurer"
var country := "Germany"
var engine := "V10 5.0L TDI"
var weight_kg := 2550
var zero_to_hundred_display := 8.0

func _ready():
	# GAMEPLAY STATS
	mass = 2550.0
	horsepower = 313
	max_rpm = 4500.0
	idle_rpm = 700.0
	zero_to_hundred = 8.0
	top_speed_kmh = 216

	transmission = "Four wheel drive"
	gearbox = "Automatic"
	suspension = "Air"
	has_turbo = true
	is_diesel = true

	# Huge, heavy diesel SUV: 750 Nm of shove, slow to turn, stops like a truck
	turn_speed = 1.90
	brake_strength = 15.0
	lateral_friction = 1.05

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [
		4.15, # 1st
		2.37, # 2nd
		1.56, # 3rd
		1.16, # 4th
		0.86, # 5th
		0.69  # 6th
	]
	shift_up_rpm = 4200
	shift_down_rpm = 1500

	apply_stats()
