extends CarController

# 2001 Mercedes-Benz S320 CDI (W220): 3.2 L turbo-diesel straight six, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Baron"
var country := "Germany"
var engine := "L6 3.2L CDI"
var weight_kg := 1850
var zero_to_hundred_display := 7.9

func _ready():
	# GAMEPLAY STATS
	mass = 1850.0
	horsepower = 197
	max_rpm = 4800.0
	idle_rpm = 650.0
	zero_to_hundred = 7.9
	top_speed_kmh = 230

	transmission = "Rear wheel drive"
	has_turbo = true
	is_diesel = true

	# Air-sprung flagship: calm, planted, effortless
	turn_speed = 2.30
	brake_strength = 11.8
	lateral_friction = 1.00

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [3.59, 2.19, 1.41, 1.00, 0.83]
	shift_up_rpm = 4400
	shift_down_rpm = 1500

	apply_stats()
