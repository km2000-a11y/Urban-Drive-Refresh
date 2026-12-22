extends CarController

# 2010 Infiniti FX37 (S51): 3.7 L VQ37 V6, 7-speed automatic, all-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Panther"
var country := "Japan"
var engine := "V6 3.7L"
var weight_kg := 1950
var zero_to_hundred_display := 6.4

func _ready():
	# GAMEPLAY STATS
	mass = 1950.0
	horsepower = 325
	max_rpm = 7500.0
	idle_rpm = 650.0
	zero_to_hundred = 6.4
	top_speed_kmh = 250

	transmission = "Four wheel drive"

	# Sporty crossover on 20s: heavy but grippy, rear-biased AWD, rev-happy V6
	turn_speed = 2.30
	brake_strength = 11.5
	lateral_friction = 1.00

	# 7-speed automatic
	gear_count = 7
	gear_ratios = [
		4.78, # 1st
		3.10, # 2nd
		1.98, # 3rd
		1.37, # 4th
		1.00, # 5th
		0.87, # 6th
		0.78  # 7th
	]
	shift_up_rpm = 7000
	shift_down_rpm = 2500

	apply_stats()
