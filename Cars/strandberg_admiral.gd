extends CarController

# 2010 Volvo S80 T6 AWD Executive: 3.0 L turbo straight six, 6-speed automatic, all-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Strandberg Admiral"
var country := "Sweden"
var engine := "L6 3.0L Turbo"
var weight_kg := 1817
var zero_to_hundred_display := 6.7

func _ready():
	# GAMEPLAY STATS
	mass = 1817.0
	horsepower = 304
	max_rpm = 6500.0
	idle_rpm = 650.0
	zero_to_hundred = 6.9
	top_speed_kmh = 250

	transmission = "Four wheel drive"
	has_turbo = true

	# Boardroom on wheels: early torque, soft and composed
	turn_speed = 2.34
	brake_strength = 12.0
	lateral_friction = 1.04

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [4.15, 2.37, 1.56, 1.16, 0.86, 0.69]
	shift_up_rpm = 5900
	shift_down_rpm = 2000

	apply_stats()
