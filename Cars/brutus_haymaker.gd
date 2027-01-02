extends CarController

# 2003 Chevrolet Silverado SS: 6.0 L V8, 4-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Haymaker"
var country := "USA"
var engine := "V8 6.0L"
var weight_kg := 2390
var zero_to_hundred_display := 6.6

func _ready():
	# GAMEPLAY STATS
	mass = 2390.0
	horsepower = 345
	max_rpm = 5800.0
	idle_rpm = 600.0
	zero_to_hundred = 6.2
	top_speed_kmh = 233

	transmission = "Four wheel drive"
	gearbox = "Automatic"
	suspension = "Solid axle"

	# Lowered street pickup: strong pull and sure feet, but a lot of truck to turn
	turn_speed = 2.08
	brake_strength = 11.6
	lateral_friction = 0.99

	gear_count = 4
	gear_ratios = [3.06, 1.63, 1.00, 0.70]
	shift_up_rpm = 5500
	shift_down_rpm = 1900

	apply_stats()
