extends CarController

# 2008 Jaguar XF 2.7 Diesel (X250): 2.7 L twin-turbo diesel V6, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Carbonblower"
var country := "UK"
var engine := "V6 2.7L TD"
var weight_kg := 1771
var zero_to_hundred_display := 7.9

func _ready():
	# GAMEPLAY STATS
	mass = 1771.0
	horsepower = 205
	max_rpm = 4800.0
	idle_rpm = 700.0
	zero_to_hundred = 7.9
	top_speed_kmh = 238

	transmission = "Rear wheel drive"
	has_turbo = true
	is_diesel = true

	# Relaxed executive saloon: light steering, strong diesel pull, still likes to move its tail
	turn_speed = 2.42
	brake_strength = 12.6
	lateral_friction = 1.05

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [4.17, 2.34, 1.52, 1.14, 0.87, 0.69]
	shift_up_rpm = 4400
	shift_down_rpm = 1600

	apply_stats()
