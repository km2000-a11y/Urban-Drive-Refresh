extends CarController

# 1996 Mercedes-Benz SL 500 (R129): 5.0 L V8, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Regent"
var country := "Germany"
var engine := "V8 5.0L"
var weight_kg := 1835
var zero_to_hundred_display := 6.5

func _ready():
	# GAMEPLAY STATS
	mass = 1835.0
	horsepower = 320
	max_rpm = 6000.0
	idle_rpm = 650.0
	zero_to_hundred = 6.2
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"

	# Heavy, dignified cruiser: planted at speed, slides gently when provoked
	turn_speed = 2.38
	brake_strength = 12.8
	lateral_friction = 1.04

	gear_count = 5
	gear_ratios = [3.59, 2.19, 1.41, 1.00, 0.83]
	shift_up_rpm = 5700
	shift_down_rpm = 2300

	apply_stats()
