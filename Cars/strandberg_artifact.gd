extends CarController

# 1986 Volvo 740 Turbo: 2.3 L turbo four, 5-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Strandberg Artifact"
var country := "Sweden"
var engine := "L4 2.3L Turbo"
var weight_kg := 1330
var zero_to_hundred_display := 7.5

func _ready():
	# GAMEPLAY STATS
	mass = 1330.0
	horsepower = 160
	max_rpm = 6200.0
	idle_rpm = 800.0
	zero_to_hundred = 7.5
	top_speed_kmh = 233

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Solid axle"
	has_turbo = true

	# A brick with a turbo: waits, shoves, then swings its tail about
	turn_speed = 2.38
	brake_strength = 11.2
	lateral_friction = 1.00

	gear_count = 5
	gear_ratios = [4.03, 2.16, 1.37, 1.00, 0.79]
	shift_up_rpm = 5800
	shift_down_rpm = 2200

	apply_stats()
