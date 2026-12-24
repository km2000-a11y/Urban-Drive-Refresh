extends CarController

# 2004 Volkswagen Golf (Mk5) 1.9 TDI, chipped to 250 hp: every bit of it through the front wheels.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Smokescreen"
var country := "Germany"
var engine := "L4 1.9L TDI (tuned)"
var weight_kg := 1240
var zero_to_hundred_display := 6.6

func _ready():
	# GAMEPLAY STATS
	mass = 1240.0
	horsepower = 250
	max_rpm = 5000.0
	idle_rpm = 850.0
	zero_to_hundred = 6.7   # on paper; wheelspin costs it about a second
	top_speed_kmh = 238

	transmission = "Front wheel drive"
	has_turbo = true
	is_diesel = true

	# The joke: spins its front tyres into third gear and tries to change lanes by itself
	fwd_wheelspin = 1.0
	torque_steer = 0.75
	soot_level = 1.0

	turn_speed = 2.60
	brake_strength = 12.0
	lateral_friction = 1.00

	# 5-speed manual
	gear_count = 5
	gear_ratios = [3.50, 1.94, 1.23, 0.84, 0.68]
	shift_up_rpm = 4500
	shift_down_rpm = 1700

	apply_stats()
