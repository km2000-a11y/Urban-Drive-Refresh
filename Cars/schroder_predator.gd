extends CarController

# 2002 Porsche 911 Turbo (996): 3.6 L twin-turbo flat six, 6-speed manual, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Predator"
var country := "Germany"
var engine := "H6 3.6L Biturbo"
var weight_kg := 1540
var zero_to_hundred_display := 4.2

func _ready():
	# GAMEPLAY STATS
	mass = 1540.0
	horsepower = 420
	max_rpm = 6750.0
	idle_rpm = 800.0
	zero_to_hundred = 4.2
	top_speed_kmh = 305

	transmission = "Four wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"
	has_turbo = true

	# Four driven wheels and an engine over the back pair: launches like nothing else here
	turn_speed = 2.90
	brake_strength = 16.0
	lateral_friction = 1.18

	gear_count = 6
	gear_ratios = [3.82, 2.05, 1.41, 1.12, 0.92, 0.75]
	shift_up_rpm = 6500
	shift_down_rpm = 2700

	apply_stats()
