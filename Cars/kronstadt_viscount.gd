extends CarController

# 2004 Mercedes-Benz E 500 Estate (S211): 5.0 L V8, 7-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Viscount"
var country := "Germany"
var engine := "V8 5.0L"
var weight_kg := 1790
var zero_to_hundred_display := 6.5

func _ready():
	# GAMEPLAY STATS
	mass = 1790.0
	horsepower = 306
	max_rpm = 6300.0
	idle_rpm = 650.0
	zero_to_hundred = 6.5
	top_speed_kmh = 250

	transmission = "Rear wheel drive"

	# Soft and stately until you floor it, then the tail wakes up
	turn_speed = 2.40
	brake_strength = 13.0
	lateral_friction = 1.04

	gear_count = 7
	gear_ratios = [4.38, 2.86, 1.92, 1.37, 1.00, 0.82, 0.73]
	shift_up_rpm = 5900
	shift_down_rpm = 2600

	apply_stats()
