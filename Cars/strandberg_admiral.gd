extends CarController

# 2004 Volvo S80 2.5T: 2.5 L light-pressure turbo five, 5-speed automatic, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Strandberg Admiral"
var country := "Sweden"
var engine := "L5 2.5L Turbo"
var weight_kg := 1590
var zero_to_hundred_display := 7.6

func _ready():
	# GAMEPLAY STATS
	mass = 1590.0
	horsepower = 210
	max_rpm = 6200.0
	idle_rpm = 650.0
	zero_to_hundred = 6.7
	top_speed_kmh = 249

	transmission = "Front wheel drive"
	has_turbo = true

	# Boardroom on wheels: early turbo torque, soft and composed, pushes wide when hurried
	turn_speed = 2.34
	brake_strength = 12.0
	lateral_friction = 1.04

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [4.77, 2.99, 1.96, 1.32, 1.02]
	shift_up_rpm = 5900
	shift_down_rpm = 2000

	apply_stats()
