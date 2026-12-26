extends CarController

# 2008 Hyundai Genesis Coupe 3.8: 3.8 L V6, 6-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Haechi Exodus"
var country := "South Korea"
var engine := "V6 3.8L"
var weight_kg := 1537
var zero_to_hundred_display := 5.9

func _ready():
	# GAMEPLAY STATS
	mass = 1537.0
	horsepower = 306
	max_rpm = 6800.0
	idle_rpm = 650.0
	zero_to_hundred = 5.9
	top_speed_kmh = 240

	transmission = "Rear wheel drive"

	# Stiff, honest rear-drive coupe: grippy front, happy to slide
	turn_speed = 2.58
	brake_strength = 13.4
	lateral_friction = 1.08

	# 6-speed manual
	gear_count = 6
	gear_ratios = [3.85, 2.32, 1.62, 1.23, 1.00, 0.79]
	shift_up_rpm = 6400
	shift_down_rpm = 2300

	apply_stats()
