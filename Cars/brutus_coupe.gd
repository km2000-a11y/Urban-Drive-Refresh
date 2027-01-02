extends CarController

# 2003 Ford Mustang GT: 4.6 L V8, 5-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Coupe"
var country := "USA"
var engine := "V8 4.6L"
var weight_kg := 1500
var zero_to_hundred_display := 5.9

func _ready():
	# GAMEPLAY STATS
	mass = 1500.0
	horsepower = 260
	max_rpm = 5900.0
	idle_rpm = 700.0
	zero_to_hundred = 5.9
	top_speed_kmh = 232

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Solid axle"

	# Plain honest V8 coupe: easy shove, lively tail, happiest a little sideways
	turn_speed = 2.56
	brake_strength = 12.4
	lateral_friction = 1.03

	gear_count = 5
	gear_ratios = [3.37, 1.99, 1.33, 1.00, 0.67]
	shift_up_rpm = 5600
	shift_down_rpm = 2100

	apply_stats()
