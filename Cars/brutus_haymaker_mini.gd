extends CarController

# 1992 GMC Typhoon: 4.3 L turbo V6, 4-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Haymaker Mini"
var country := "USA"
var engine := "V6 4.3L Turbo"
var weight_kg := 1735
var zero_to_hundred_display := 5.4

func _ready():
	# GAMEPLAY STATS
	mass = 1735.0
	horsepower = 280
	max_rpm = 4900.0
	idle_rpm = 700.0
	zero_to_hundred = 5.4
	top_speed_kmh = 212

	transmission = "Four wheel drive"
	gearbox = "Automatic"
	suspension = "Solid axle"
	has_turbo = true

	# A small truck that leaves the line like a sports car, then runs out of breath
	turn_speed = 2.32
	brake_strength = 11.6
	lateral_friction = 1.02

	gear_count = 4
	gear_ratios = [3.06, 1.63, 1.00, 0.70]
	shift_up_rpm = 4700
	shift_down_rpm = 1900

	apply_stats()
