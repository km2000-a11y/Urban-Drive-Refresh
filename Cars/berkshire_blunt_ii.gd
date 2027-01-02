extends CarController

# 2009 Jaguar XFR: 5.0 L supercharged V8, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Blunt II"
var country := "UK"
var engine := "V8 5.0L Supercharged"
var weight_kg := 1891
var zero_to_hundred_display := 4.9

func _ready():
	# GAMEPLAY STATS
	mass = 1891.0
	horsepower = 503
	max_rpm = 6800.0
	idle_rpm = 700.0
	zero_to_hundred = 4.9
	top_speed_kmh = 265   # limited to 250 when new

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "Multi-link"
	has_supercharger = true

	# Quick-witted for its size: sharper to turn than the German saloons, strong from any revs
	turn_speed = 2.56
	brake_strength = 14.0
	lateral_friction = 1.08

	gear_count = 6
	gear_ratios = [4.17, 2.34, 1.52, 1.14, 0.87, 0.69]
	shift_up_rpm = 6400
	shift_down_rpm = 2000

	apply_stats()
