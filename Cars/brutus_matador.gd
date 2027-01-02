extends CarController

# 1993 Ford Taurus SHO: 3.0 L V6 (24 valves, 7300 rpm), 5-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Matador"
var country := "USA"
var engine := "V6 3.0L"
var weight_kg := 1520
var zero_to_hundred_display := 6.8

func _ready():
	# GAMEPLAY STATS
	mass = 1520.0
	horsepower = 220
	max_rpm = 7300.0
	idle_rpm = 700.0
	zero_to_hundred = 6.8
	top_speed_kmh = 235

	transmission = "Front wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"

	# Soft family-saloon chassis with a sports engine
	turn_speed = 2.44
	brake_strength = 12.0
	lateral_friction = 1.05

	gear_count = 5
	gear_ratios = [3.21, 2.09, 1.38, 1.02, 0.74]
	shift_up_rpm = 7100
	shift_down_rpm = 2500

	apply_stats()
