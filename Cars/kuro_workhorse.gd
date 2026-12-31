extends CarController

# 2006 Toyota Tacoma Double Cab: 4.0 L V6 with the factory supercharger, 5-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kuro Workhorse"
var country := "Japan"
var engine := "V6 4.0L Supercharged"
var weight_kg := 1870
var zero_to_hundred_display := 6.9

func _ready():
	# GAMEPLAY STATS
	mass = 1870.0
	horsepower = 304
	max_rpm = 5800.0
	idle_rpm = 700.0
	zero_to_hundred = 6.9
	top_speed_kmh = 242

	transmission = "Four wheel drive"
	has_supercharger = true

	# The lightest brute: quick off the line on four driven wheels, tall and tippy in fast bends
	turn_speed = 2.22
	brake_strength = 11.8
	lateral_friction = 1.00

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [3.52, 2.04, 1.4, 1.0, 0.72]
	shift_up_rpm = 5400
	shift_down_rpm = 2100

	apply_stats()
