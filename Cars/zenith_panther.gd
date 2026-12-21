extends CarController

# 2010 Infiniti FX37 (S51) body. Keeps the stats it had as an FX45: 4.5 L V8, 5-speed automatic, all-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Panther"
var country := "Japan"
var engine := "V8 4.5L"
var weight_kg := 1940
var zero_to_hundred_display := 6.4

func _ready():
	# GAMEPLAY STATS
	mass = 1940.0
	horsepower = 315
	max_rpm = 6600.0
	idle_rpm = 650.0
	zero_to_hundred = 5.9
	top_speed_kmh = 250   # electronically limited

	transmission = "Four wheel drive"

	# Sporty crossover on 20s: heavy but grippy, rear-biased AWD
	turn_speed = 2.30
	brake_strength = 11.5
	lateral_friction = 1.00

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [
		3.84, # 1st
		2.36, # 2nd
		1.53, # 3rd
		1.00, # 4th
		0.83  # 5th
	]
	shift_up_rpm = 6300
	shift_down_rpm = 2000

	apply_stats()
