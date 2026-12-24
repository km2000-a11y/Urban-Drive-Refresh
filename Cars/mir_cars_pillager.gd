extends CarController

# 2003 Mercury Marauder: 4.6 L DOHC V8, 4-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Mir Cars Pillager"
var country := "USA"
var engine := "V8 4.6L"
var weight_kg := 1903
var zero_to_hundred_display := 7.8

func _ready():
	# GAMEPLAY STATS
	mass = 1903.0
	horsepower = 302
	max_rpm = 6250.0
	idle_rpm = 650.0
	zero_to_hundred = 6.9
	top_speed_kmh = 250  # electronically limited

	transmission = "Rear wheel drive"

	# Stiffened full-size sedan: tidier than it looks, with strong brakes
	turn_speed = 2.22
	brake_strength = 12.0
	lateral_friction = 1.03

	# 4R75W 4-speed automatic
	gear_count = 4
	gear_ratios = [2.84, 1.55, 1.00, 0.70]
	shift_up_rpm = 5900
	shift_down_rpm = 1900

	apply_stats()
