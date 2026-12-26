extends CarController

# 2008 Jaguar XKR (X150): 4.2 L supercharged V8, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Mark E"
var country := "UK"
var engine := "V8 4.2L"
var weight_kg := 1715
var zero_to_hundred_display := 5.0

func _ready():
	# GAMEPLAY STATS
	mass = 1715.0
	horsepower = 420
	max_rpm = 6400.0
	idle_rpm = 650.0
	zero_to_hundred = 5.0
	top_speed_kmh = 280

	transmission = "Rear wheel drive"
	has_supercharger = true

	# Supercharged grand tourer: huge midrange, happy to slide, softer than the pure sports cars
	turn_speed = 2.70
	brake_strength = 13.4
	lateral_friction = 1.09

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [4.17, 2.34, 1.52, 1.14, 0.87, 0.69]
	shift_up_rpm = 6000
	shift_down_rpm = 2100

	apply_stats()
