extends CarController

# 1996 Aston Martin DB7: 3.2 L supercharged straight six, 5-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire L6-S"
var country := "UK"
var engine := "L6 3.2L Supercharged"
var weight_kg := 1700
var zero_to_hundred_display := 5.8

func _ready():
	# GAMEPLAY STATS
	mass = 1700.0
	horsepower = 335
	max_rpm = 6000.0
	idle_rpm = 700.0
	zero_to_hundred = 5.8
	top_speed_kmh = 266

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Double wishbone"
	has_supercharger = true

	# Smooth grand tourer: easy balance, never in a hurry to let go
	turn_speed = 2.6
	brake_strength = 12.6
	lateral_friction = 1.05

	gear_count = 5
	gear_ratios = [3.55, 2.04, 1.40, 1.00, 0.76]
	shift_up_rpm = 5700
	shift_down_rpm = 2100

	apply_stats()
