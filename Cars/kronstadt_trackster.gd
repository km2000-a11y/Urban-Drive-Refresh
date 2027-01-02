extends CarController

# 2009 Mercedes-Benz SL65 AMG Black Series: 6.0 L twin-turbo V12, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Trackster"
var country := "Germany"
var engine := "V12 6.0L Biturbo"
var weight_kg := 1870
var zero_to_hundred_display := 3.9

func _ready():
	# GAMEPLAY STATS
	mass = 1870.0
	horsepower = 670
	max_rpm = 5900.0
	idle_rpm = 700.0
	zero_to_hundred = 3.9
	top_speed_kmh = 320

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "Double wishbone"
	has_turbo = true

	# 1000 Nm through two wheels: devastating in a straight line, hard work anywhere else
	turn_speed = 2.78
	brake_strength = 16.4
	lateral_friction = 1.18

	gear_count = 5
	gear_ratios = [3.59, 2.19, 1.41, 1.00, 0.83]
	shift_up_rpm = 5700
	shift_down_rpm = 2100

	apply_stats()
