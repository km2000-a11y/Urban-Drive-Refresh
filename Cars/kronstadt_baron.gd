extends CarController

# 2002 Mercedes-Benz S500 (W220): 5.0 L V8, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Baron"
var country := "Germany"
var engine := "V8 5.0L"
var weight_kg := 1855
var zero_to_hundred_display := 6.5

func _ready():
	# GAMEPLAY STATS
	mass = 1855.0
	horsepower = 306
	max_rpm = 6000.0
	idle_rpm = 650.0
	zero_to_hundred = 6.5
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"

	# Air-sprung flagship: calm, planted, effortless
	turn_speed = 2.30
	brake_strength = 11.8
	lateral_friction = 1.00

	gear_count = 5
	gear_ratios = [3.59, 2.19, 1.41, 1.00, 0.83]
	shift_up_rpm = 5800
	shift_down_rpm = 1900

	apply_stats()
