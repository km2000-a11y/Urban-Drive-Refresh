extends CarController

# 2009 Jaguar XF 3.0 V6 Diesel S (X250): 3.0 L twin-turbo diesel V6, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Ocelot"
var country := "UK"
var engine := "V6 3.0L TD"
var weight_kg := 1820
var zero_to_hundred_display := 6.4

func _ready():
	# GAMEPLAY STATS
	mass = 1820.0
	horsepower = 275
	max_rpm = 4800.0
	idle_rpm = 700.0
	zero_to_hundred = 6.4
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"
	has_turbo = true
	is_diesel = true

	# Sports saloon: quick, light steering, pushes its tail out on all that torque
	turn_speed = 2.50
	brake_strength = 13.2
	lateral_friction = 1.06

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [4.17, 2.34, 1.52, 1.14, 0.87, 0.69]
	shift_up_rpm = 4400
	shift_down_rpm = 1600

	apply_stats()
