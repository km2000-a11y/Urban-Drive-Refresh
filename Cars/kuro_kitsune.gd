extends CarController

# 1994 Toyota MR2 Turbo (SW20): 2.0 L turbo four, mid-engined, 5-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Kuro Kitsune"
var country := "Japan"
var engine := "L4 2.0L TURBO"
var weight_kg := 1270
var zero_to_hundred_display := 6.0

func _ready():
	# GAMEPLAY STATS
	mass = 1270.0
	horsepower = 245
	max_rpm = 7200.0
	idle_rpm = 850.0
	zero_to_hundred = 6.0
	top_speed_kmh = 250

	transmission = "Rear wheel drive"
	has_turbo = true

	# Mid-engined: darts into corners, tail comes round if you lift
	turn_speed = 2.90
	brake_strength = 13.0
	lateral_friction = 1.10

	# 5-speed manual
	gear_count = 5
	gear_ratios = [3.23, 1.91, 1.26, 0.92, 0.73]
	shift_up_rpm = 6800
	shift_down_rpm = 3000

	apply_stats()
