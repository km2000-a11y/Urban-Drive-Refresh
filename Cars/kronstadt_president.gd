extends CarController

# 2004 Mercedes-Benz CL600: 5.5 L twin-turbo V12, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt President"
var country := "Germany"
var engine := "V12 5.5L Biturbo"
var weight_kg := 1990
var zero_to_hundred_display := 4.8

func _ready():
	# GAMEPLAY STATS
	mass = 1990.0
	horsepower = 500
	max_rpm = 5900.0
	idle_rpm = 600.0
	zero_to_hundred = 4.8
	top_speed_kmh = 292

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "Air"
	has_turbo = true

	# Two tonnes of silence with 800 Nm behind it: effortless, never agile
	turn_speed = 2.42
	brake_strength = 15.0
	lateral_friction = 1.10

	gear_count = 5
	gear_ratios = [3.59, 2.19, 1.41, 1.00, 0.83]
	shift_up_rpm = 5600
	shift_down_rpm = 1800

	apply_stats()
