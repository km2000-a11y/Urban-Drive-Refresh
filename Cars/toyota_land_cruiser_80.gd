extends CarController

# 1997 Toyota Land Cruiser 80 4.2 TD: 24-valve turbo-diesel straight six, 5-speed manual, permanent four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Mir Cars Nightwolf"
var country := "UAE"
var engine := "L6 4.2L TD"
var weight_kg := 2220
var zero_to_hundred_display := 11.4

func _ready():
	# GAMEPLAY STATS
	mass = 2220.0
	horsepower = 168
	max_rpm = 4400.0
	idle_rpm = 650.0
	zero_to_hundred = 11.4
	top_speed_kmh = 190

	transmission = "Four wheel drive"
	gearbox = "Manual"
	suspension = "Solid axle"
	has_turbo = true
	is_diesel = true

	# Tall live-axle off-roader: slow, heavy steering, never upset
	turn_speed = 1.95
	brake_strength = 13.0
	lateral_friction = 1.02

	# 5-speed manual
	gear_count = 5
	gear_ratios = [4.08, 2.29, 1.49, 1.00, 0.88]
	shift_up_rpm = 4000
	shift_down_rpm = 1500

	apply_stats()
