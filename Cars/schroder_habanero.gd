extends CarController

# 2005 Porsche Cayenne S: 4.5 L V8, 6-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Habanero"
var country := "Germany"
var engine := "V8 4.5L"
var weight_kg := 2245
var zero_to_hundred_display := 6.9

func _ready():
	# GAMEPLAY STATS
	mass = 2245.0
	horsepower = 340
	max_rpm = 6700.0
	idle_rpm = 650.0
	zero_to_hundred = 6.9
	top_speed_kmh = 253

	transmission = "Four wheel drive"

	# Heavy, but the sharpest SUV here: strong brakes, plenty of grip, slow to change its mind
	turn_speed = 2.25
	brake_strength = 13.4
	lateral_friction = 1.05

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [4.15, 2.37, 1.56, 1.16, 0.86, 0.69]
	shift_up_rpm = 6200
	shift_down_rpm = 2300

	apply_stats()
