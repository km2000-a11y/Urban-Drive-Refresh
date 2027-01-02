extends CarController

# 1999 Audi S3: 1.8 L turbo four, 6-speed manual, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Compaque"
var country := "Germany"
var engine := "L4 1.8L Turbo"
var weight_kg := 1375
var zero_to_hundred_display := 6.9

func _ready():
	# GAMEPLAY STATS
	mass = 1375.0
	horsepower = 207
	max_rpm = 6800.0
	idle_rpm = 800.0
	zero_to_hundred = 6.9
	top_speed_kmh = 238

	transmission = "Four wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"
	has_turbo = true

	# Compact and sure-footed: pulls itself out of corners, nose-led at the limit
	turn_speed = 2.62
	brake_strength = 12.6
	lateral_friction = 1.07

	gear_count = 6
	gear_ratios = [3.42, 2.11, 1.43, 1.09, 0.87, 0.72]
	shift_up_rpm = 6500
	shift_down_rpm = 2500

	apply_stats()
