extends CarController

# 2000 Mercedes-Benz E55 AMG (W210): 5.4 L V8, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Atrocity"
var country := "Germany"
var engine := "V8 5.4L"
var weight_kg := 1680
var zero_to_hundred_display := 5.5

func _ready():
	# GAMEPLAY STATS
	mass = 1680.0
	horsepower = 354
	max_rpm = 6000.0
	idle_rpm = 650.0
	zero_to_hundred = 5.5
	top_speed_kmh = 262

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "Multi-link"

	# A quiet saloon with a big lazy V8: strong everywhere, tail happy if provoked
	turn_speed = 2.50
	brake_strength = 13.6
	lateral_friction = 1.07

	gear_count = 5
	gear_ratios = [3.59, 2.19, 1.41, 1.00, 0.83]
	shift_up_rpm = 5900
	shift_down_rpm = 2000

	apply_stats()
