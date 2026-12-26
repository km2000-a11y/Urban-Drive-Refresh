extends CarController

# 1998 Audi S4 Avant (B5): 2.7 L twin-turbo V6, 6-speed manual, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Blitz"
var country := "Germany"
var engine := "V6 2.7L Twin-Turbo"
var weight_kg := 1540
var zero_to_hundred_display := 5.7

func _ready():
	# GAMEPLAY STATS
	mass = 1540.0
	horsepower = 265
	max_rpm = 6600.0
	idle_rpm = 800.0
	zero_to_hundred = 5.7
	top_speed_kmh = 250

	transmission = "Four wheel drive"
	has_turbo = true

	# Grips and goes in any weather, runs wide if you rush it in
	turn_speed = 2.50
	brake_strength = 12.8
	lateral_friction = 1.10

	gear_count = 6
	gear_ratios = [3.50, 1.89, 1.32, 1.03, 0.79, 0.68]
	shift_up_rpm = 6200
	shift_down_rpm = 3000

	apply_stats()
