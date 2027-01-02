extends CarController

# 2002 Volkswagen Golf GT TDI 150: 1.9 L turbodiesel four, 6-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Compaque Turbodiesel"
var country := "Germany"
var engine := "L4 1.9L Turbodiesel"
var weight_kg := 1300
var zero_to_hundred_display := 8.6

func _ready():
	# GAMEPLAY STATS
	mass = 1300.0
	horsepower = 150
	max_rpm = 4800.0
	idle_rpm = 850.0
	zero_to_hundred = 8.6
	top_speed_kmh = 216

	transmission = "Front wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"
	has_turbo = true
	is_diesel = true

	# Honest diesel hatch: strong mid-range shove, tidy and easy
	turn_speed = 2.52
	brake_strength = 11.8
	lateral_friction = 1.0

	gear_count = 6
	gear_ratios = [3.62, 1.96, 1.21, 0.87, 0.70, 0.59]
	shift_up_rpm = 4300
	shift_down_rpm = 1700

	apply_stats()
