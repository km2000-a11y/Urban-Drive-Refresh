extends CarController

# 1997 Mercedes-Benz C 230 Kompressor (W202): 2.3 L supercharged four, 5-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kronstadt Kompressor"
var country := "Germany"
var engine := "L4 2.3L Kompressor"
var weight_kg := 1390
var zero_to_hundred_display := 7.3

func _ready():
	# GAMEPLAY STATS
	mass = 1390.0
	horsepower = 193
	max_rpm = 6200.0
	idle_rpm = 750.0
	zero_to_hundred = 7.1
	top_speed_kmh = 239

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "Multi-link"
	has_supercharger = true

	# Solid and light on its feet: even pull from low revs, tidy rear-drive balance
	turn_speed = 2.58
	brake_strength = 11.8
	lateral_friction = 1.06

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [3.93, 2.41, 1.49, 1.0, 0.83]
	shift_up_rpm = 5800
	shift_down_rpm = 2200

	apply_stats()
