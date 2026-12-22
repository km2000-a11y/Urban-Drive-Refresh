extends CarController

# 1999 Lincoln Continental: 4.6 L DOHC V8, 4-speed automatic, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Ambassador"
var country := "USA"
var engine := "V8 4.6L"
var weight_kg := 1755
var zero_to_hundred_display := 6.6

func _ready():
	# GAMEPLAY STATS
	mass = 1755.0
	horsepower = 275
	max_rpm = 6000.0
	idle_rpm = 650.0
	zero_to_hundred = 6.9
	top_speed_kmh = 240   # 149 mph

	transmission = "Front wheel drive"

	# Big soft land yacht: wafts, leans and understeers
	turn_speed = 2.15
	brake_strength = 10.8
	lateral_friction = 0.97

	gear_count = 4
	gear_ratios = [2.77, 1.54, 1.00, 0.69]
	shift_up_rpm = 5700
	shift_down_rpm = 1800

	apply_stats()
