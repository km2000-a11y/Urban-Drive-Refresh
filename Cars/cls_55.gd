extends CarController

# 1996 Volvo 850R: 2.3 L turbo five, 5-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Strandberg Brick"
var country := "Sweden"
var engine := "L5 2.3L Turbo"
var weight_kg := 1540
var zero_to_hundred_display := 6.7

func _ready():
	# GAMEPLAY STATS
	mass = 1540.0
	horsepower = 250
	max_rpm = 6500.0
	idle_rpm = 750.0
	zero_to_hundred = 6.5
	top_speed_kmh = 250

	transmission = "Front wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"
	has_turbo = true

	# Square wagon with a big turbo: quick in a straight line, pushes wide when hurried
	turn_speed = 2.45
	brake_strength = 12.2
	lateral_friction = 1.06

	gear_count = 5
	gear_ratios = [3.38, 1.90, 1.28, 0.95, 0.72]
	shift_up_rpm = 6200
	shift_down_rpm = 2400

	apply_stats()
