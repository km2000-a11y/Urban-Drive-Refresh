extends CarController

# 2007 BMW 635d Coupe (E63): 3.0 L twin-turbo diesel straight six, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Eisenach Lynx"
var country := "Germany"
var engine := "L6 3.0L TD"
var weight_kg := 1725
var zero_to_hundred_display := 6.3

func _ready():
	# GAMEPLAY STATS
	mass = 1725.0
	horsepower = 286
	max_rpm = 5000.0
	idle_rpm = 700.0
	zero_to_hundred = 6.3
	top_speed_kmh = 250   # electronically limited

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "MacPherson"
	has_turbo = true
	is_diesel = true

	# Big grand-touring coupe: planted, smooth, rear-driven
	turn_speed = 2.50
	brake_strength = 13.0
	lateral_friction = 1.04

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [4.17, 2.34, 1.52, 1.14, 0.87, 0.69]
	shift_up_rpm = 4600
	shift_down_rpm = 1600

	apply_stats()
