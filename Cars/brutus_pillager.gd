extends CarController

# 2005 Ford Mustang GT Convertible: 4.6 L V8, 5-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Pillager"
var country := "USA"
var engine := "V8 4.6L"
var weight_kg := 1640
var zero_to_hundred_display := 5.6

func _ready():
	# GAMEPLAY STATS
	mass = 1640.0
	horsepower = 300
	max_rpm = 6250.0
	idle_rpm = 700.0
	zero_to_hundred = 5.6
	top_speed_kmh = 240

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Solid axle"

	# Roof down, V8 up front, a live axle behind: easy shove and a lively tail
	turn_speed = 2.54
	brake_strength = 12.8
	lateral_friction = 1.04

	gear_count = 5
	gear_ratios = [3.38, 2.00, 1.32, 1.00, 0.68]
	shift_up_rpm = 6000
	shift_down_rpm = 2200

	apply_stats()
