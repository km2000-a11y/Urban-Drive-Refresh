extends CarController

# 1997 Audi A8 4.2 quattro (D2): 4.2 L V8, 5-speed automatic, four-wheel drive, aluminium body.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Chancellor"
var country := "Germany"
var engine := "V8 4.2L"
var weight_kg := 1750
var zero_to_hundred_display := 7.3

func _ready():
	# GAMEPLAY STATS
	mass = 1750.0
	horsepower = 300
	max_rpm = 6500.0
	idle_rpm = 650.0
	zero_to_hundred = 6.9
	top_speed_kmh = 253

	transmission = "Four wheel drive"

	# Aluminium flagship: lighter than it looks, sure-footed in every weather
	turn_speed = 2.38
	brake_strength = 12.0
	lateral_friction = 1.05

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [3.57, 2.20, 1.51, 1.00, 0.80]
	shift_up_rpm = 6100
	shift_down_rpm = 2200

	apply_stats()
