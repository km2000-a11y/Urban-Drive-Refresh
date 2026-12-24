extends CarController

# 2006 Mazdaspeed 6: 2.3 L DISI turbo I4, 6-speed manual, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kaze Typhoon"
var country := "Japan"
var engine := "L4 2.3L Turbo"
var weight_kg := 1590
var zero_to_hundred_display := 5.8

func _ready():
	# GAMEPLAY STATS
	mass = 1590.0
	horsepower = 274
	max_rpm = 6700.0
	idle_rpm = 750.0
	zero_to_hundred = 5.8
	top_speed_kmh = 240   # electronically limited

	transmission = "Four wheel drive"
	has_turbo = true

	# Sharp sports sedan: grippy 4WD, keen turn-in
	turn_speed = 2.55
	brake_strength = 12.5
	lateral_friction = 1.06

	# 6-speed manual
	gear_count = 6
	gear_ratios = [
		3.21, # 1st
		1.95, # 2nd
		1.30, # 3rd
		1.03, # 4th
		0.84, # 5th
		0.72  # 6th
	]
	shift_up_rpm = 6500
	shift_down_rpm = 2500

	apply_stats()
