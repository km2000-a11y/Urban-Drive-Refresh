extends CarController

# 2009 Chevrolet Corvette ZR1: 6.2 L supercharged V8, 6-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus R-1Z"
var country := "USA"
var engine := "V8 6.2L Supercharged"
var weight_kg := 1512
var zero_to_hundred_display := 3.5

func _ready():
	# GAMEPLAY STATS
	mass = 1512.0
	horsepower = 638
	max_rpm = 6600.0
	idle_rpm = 650.0
	zero_to_hundred = 3.5
	top_speed_kmh = 330

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Double wishbone"
	has_supercharger = true

	# Carbon brakes and wide tyres hold on to a mountain of torque
	turn_speed = 2.95
	brake_strength = 15.0
	lateral_friction = 1.14

	gear_count = 6
	gear_ratios = [2.29, 1.61, 1.21, 1.00, 0.81, 0.67]
	shift_up_rpm = 6300
	shift_down_rpm = 2300

	apply_stats()
