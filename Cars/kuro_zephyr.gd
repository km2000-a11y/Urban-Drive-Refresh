extends CarController

# 2007 Lexus IS 350: 3.5 L V6, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kuro Zephyr"
var country := "Japan"
var engine := "V6 3.5L"
var weight_kg := 1600
var zero_to_hundred_display := 5.6

func _ready():
	# GAMEPLAY STATS
	mass = 1600.0
	horsepower = 306
	max_rpm = 6800.0
	idle_rpm = 650.0
	zero_to_hundred = 5.6
	top_speed_kmh = 250

	transmission = "Rear wheel drive"

	# Smallest car in the class: quick off the line and light on its feet
	turn_speed = 2.52
	brake_strength = 12.8
	lateral_friction = 1.08

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [3.52, 2.04, 1.40, 1.00, 0.72, 0.59]
	shift_up_rpm = 6400
	shift_down_rpm = 2300

	apply_stats()
