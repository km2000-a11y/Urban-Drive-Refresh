extends CarController

# 1987 BMW M3 (E30): 2.3 L four, 5-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Eisenach Margay"
var country := "Germany"
var engine := "L4 2.3L"
var weight_kg := 1165
var zero_to_hundred_display := 6.7

func _ready():
	# GAMEPLAY STATS
	mass = 1165.0
	horsepower = 200
	max_rpm = 7200.0
	idle_rpm = 850.0
	zero_to_hundred = 6.7
	top_speed_kmh = 235

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"

	# Touring-car special: light, sharp and happiest near the redline
	turn_speed = 2.85
	brake_strength = 13.2
	lateral_friction = 1.10

	# close-ratio 5-speed manual
	gear_count = 5
	gear_ratios = [3.72, 2.40, 1.77, 1.26, 1.00]
	shift_up_rpm = 6900
	shift_down_rpm = 3800

	apply_stats()
