extends CarController

# 2006 Mercedes-Benz E55 AMG (W211): 5.4 L supercharged V8, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Suits"
var country := "Germany"
var engine := "V8 5.4L Supercharged"
var weight_kg := 1835
var zero_to_hundred_display := 4.7

func _ready():
	# GAMEPLAY STATS
	mass = 1835.0
	horsepower = 469
	max_rpm = 6500.0
	idle_rpm = 650.0
	zero_to_hundred = 4.7
	top_speed_kmh = 265   # limited to 250 when new

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "Air"
	has_supercharger = true

	# Heavy but hugely strong: planted at speed, wheelspin if you are greedy
	turn_speed = 2.50
	brake_strength = 14.2
	lateral_friction = 1.08

	gear_count = 5
	gear_ratios = [3.59, 2.19, 1.41, 1.00, 0.83]
	shift_up_rpm = 6100
	shift_down_rpm = 2000

	apply_stats()
