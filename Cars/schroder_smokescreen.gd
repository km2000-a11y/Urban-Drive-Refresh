extends CarController

# 2002 Volkswagen Golf GT TDI 150: 1.9 L turbodiesel four, 6-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Smokescreen"
var country := "Germany"
var engine := "L4 1.9L Turbodiesel"
var weight_kg := 1300
var zero_to_hundred_display := 8.6

func _ready():
	# GAMEPLAY STATS
	mass = 1300.0
	horsepower = 150
	max_rpm = 4600.0
	idle_rpm = 800.0
	zero_to_hundred = 8.6
	top_speed_kmh = 216

	transmission = "Front wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"
	is_diesel = true

	# Honest diesel hatch: strong mid-range shove, tidy and easy
	turn_speed = 2.52
	brake_strength = 11.8
	lateral_friction = 1.00

	gear_count = 6
	gear_ratios = [3.78, 2.12, 1.36, 0.97, 0.77, 0.62]
	shift_up_rpm = 4200
	shift_down_rpm = 1700

	apply_stats()
