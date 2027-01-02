extends CarController

# 2006 Alfa Romeo GT 3.2: 3.2 L V6 (24 valves), 6-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Bartoli Serpent"
var country := "Italy"
var engine := "V6 3.2L"
var weight_kg := 1410
var zero_to_hundred_display := 6.7

func _ready():
	# GAMEPLAY STATS
	mass = 1410.0
	horsepower = 240
	max_rpm = 7000.0
	idle_rpm = 750.0
	zero_to_hundred = 6.7
	top_speed_kmh = 244

	transmission = "Front wheel drive"
	gearbox = "Manual"
	suspension = "Double wishbone"

	# The lightest in its class: sharp turn-in and good brakes, but it pushes wide on the power
	turn_speed = 2.72
	brake_strength = 13.4
	lateral_friction = 1.10

	gear_count = 6
	gear_ratios = [3.50, 2.24, 1.52, 1.16, 0.97, 0.82]
	shift_up_rpm = 6700
	shift_down_rpm = 2500

	apply_stats()
