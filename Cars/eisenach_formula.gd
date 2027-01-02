extends CarController

# 2007 BMW M5 (E60): 5.0 L V10 (8250 rpm), 7-speed automated manual, rear-wheel drive; no speed limiter.

# COSMETIC INFO (UI only)
var def_car_name := "Eisenach Formula"
var country := "Germany"
var engine := "V10 5.0L"
var weight_kg := 1755
var zero_to_hundred_display := 4.7

func _ready():
	# GAMEPLAY STATS
	mass = 1755.0
	horsepower = 507
	max_rpm = 8250.0
	idle_rpm = 800.0
	zero_to_hundred = 4.7
	top_speed_kmh = 305

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "Multi-link"

	# A screaming V10 in a big saloon: keep it on the boil, and mind the tail
	turn_speed = 2.72
	brake_strength = 15.2
	lateral_friction = 1.16

	gear_count = 7
	gear_ratios = [3.99, 2.65, 1.81, 1.39, 1.16, 1.00, 0.83]
	shift_up_rpm = 8000
	shift_down_rpm = 3200

	apply_stats()
