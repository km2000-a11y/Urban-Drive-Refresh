extends CarController

# 1997 Mercedes-Benz CLK GTR: 6.9 L V12 amidships, 6-speed sequential, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt LeMans"
var country := "Germany"
var engine := "V12 6.9L"
var weight_kg := 1440
var zero_to_hundred_display := 3.8

func _ready():
	# GAMEPLAY STATS
	mass = 1440.0
	horsepower = 604
	max_rpm = 7200.0
	idle_rpm = 900.0
	zero_to_hundred = 3.8
	top_speed_kmh = 320

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Double wishbone"

	# Racing car with number plates: huge grip and brakes, sharp steering
	turn_speed = 3.05
	brake_strength = 15.5
	lateral_friction = 1.22

	gear_count = 6
	gear_ratios = [2.86, 1.94, 1.50, 1.21, 1.00, 0.82]
	shift_up_rpm = 6900
	shift_down_rpm = 3000

	apply_stats()
