extends CarController

# 2009 Porsche Cayenne Diesel: 3.0 L turbo V6 diesel, 6-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Habanero"
var country := "Germany"
var engine := "V6 3.0L Turbodiesel"
var weight_kg := 2240
var zero_to_hundred_display := 8.3

func _ready():
	# GAMEPLAY STATS
	mass = 2240.0
	horsepower = 240
	max_rpm = 4600.0
	idle_rpm = 700.0
	zero_to_hundred = 7.8
	top_speed_kmh = 229

	transmission = "Four wheel drive"
	has_turbo = true

	# Heavy, but the sharpest SUV here: strong brakes, plenty of grip, slow to change its mind
	turn_speed = 2.25
	brake_strength = 13.4
	lateral_friction = 1.05

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [4.15, 2.37, 1.56, 1.16, 0.86, 0.69]
	shift_up_rpm = 4300
	shift_down_rpm = 1500

	apply_stats()
