extends CarController

# 2005 Peugeot 607 2.7 HDi: twin-turbo V6 diesel, 6-speed automatic, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Sochaux Mistral"
var country := "France"
var engine := "V6 2.7L Turbodiesel"
var weight_kg := 1795
var zero_to_hundred_display := 8.7

func _ready():
	# GAMEPLAY STATS
	mass = 1795.0
	horsepower = 204
	max_rpm = 4600.0
	idle_rpm = 700.0
	zero_to_hundred = 8.1
	top_speed_kmh = 234

	transmission = "Front wheel drive"
	gearbox = "Automatic"
	suspension = "MacPherson"
	has_turbo = true
	is_diesel = true

	# Big soft French saloon: comfortable, a lot of mid-range shove, leans in corners
	turn_speed = 2.3
	brake_strength = 12.0
	lateral_friction = 1.02

	gear_count = 6
	gear_ratios = [4.15, 2.37, 1.56, 1.16, 0.86, 0.69]
	shift_up_rpm = 4300
	shift_down_rpm = 1500

	apply_stats()
