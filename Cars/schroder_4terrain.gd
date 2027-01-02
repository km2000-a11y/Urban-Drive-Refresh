extends CarController

# 2003 Volkswagen Passat B5.5 2.5 TDI V6 180: turbodiesel V6, 6-speed manual, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder 4Terrain"
var country := "Germany"
var engine := "V6 2.5L Turbodiesel"
var weight_kg := 1625
var zero_to_hundred_display := 8.6

func _ready():
	# GAMEPLAY STATS
	mass = 1625.0
	horsepower = 180
	max_rpm = 4700.0
	idle_rpm = 800.0
	zero_to_hundred = 8.5
	top_speed_kmh = 227

	transmission = "Four wheel drive"
	gearbox = "Manual"
	suspension = "Multi-link"
	has_turbo = true
	is_diesel = true

	# Calm four-wheel drive diesel: never fast off the line, never short of grip
	turn_speed = 2.4
	brake_strength = 12.2
	lateral_friction = 1.06

	gear_count = 6
	gear_ratios = [3.50, 1.94, 1.30, 0.95, 0.77, 0.63]
	shift_up_rpm = 4300
	shift_down_rpm = 1700

	apply_stats()
