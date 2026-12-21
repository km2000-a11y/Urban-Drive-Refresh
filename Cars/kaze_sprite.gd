extends CarController

# 2004 Mazda MX-5 (NB): 1.8 L four, 6-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kaze Sprite"
var country := "Japan"
var engine := "L4 1.8L"
var weight_kg := 1100
var zero_to_hundred_display := 8.5

func _ready():
	# GAMEPLAY STATS
	mass = 1100.0
	horsepower = 142
	max_rpm = 7000.0
	idle_rpm = 850.0
	zero_to_hundred = 8.5
	top_speed_kmh = 205

	transmission = "Rear wheel drive"

	# Tiny, balanced roadster: sharp turn-in, playful tail
	turn_speed = 2.95
	brake_strength = 12.0
	lateral_friction = 1.08

	# 6-speed manual
	gear_count = 6
	gear_ratios = [
		3.76, # 1st
		2.27, # 2nd
		1.65, # 3rd
		1.26, # 4th
		1.00, # 5th
		0.84  # 6th
	]
	shift_up_rpm = 6800
	shift_down_rpm = 3000

	apply_stats()
