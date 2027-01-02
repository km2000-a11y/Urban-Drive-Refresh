extends CarController

# 1999 Lincoln Continental: 4.6 L DOHC V8, 4-speed automatic, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus BR9"
var country := "USA"
var engine := "V8 4.6L"
var weight_kg := 1755
var zero_to_hundred_display := 7.1

func _ready():
	# GAMEPLAY STATS
	mass = 1755.0
	horsepower = 275
	max_rpm = 6250.0
	idle_rpm = 650.0
	zero_to_hundred = 7.1
	top_speed_kmh = 228

	transmission = "Front wheel drive"
	gearbox = "Automatic"
	suspension = "Air"

	# Big soft land yacht: wafts, leans and pushes wide
	turn_speed = 2.24
	brake_strength = 11.4
	lateral_friction = 1.00

	gear_count = 4
	gear_ratios = [2.77, 1.54, 1.00, 0.69]
	shift_up_rpm = 5900
	shift_down_rpm = 1900

	apply_stats()
