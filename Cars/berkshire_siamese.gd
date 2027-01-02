extends CarController

# 2002 Jaguar X-Type 3.0: 3.0 L V6, 5-speed manual, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Siamese"
var country := "UK"
var engine := "V6 3.0L"
var weight_kg := 1595
var zero_to_hundred_display := 7.0

func _ready():
	# GAMEPLAY STATS
	mass = 1595.0
	horsepower = 231
	max_rpm = 6800.0
	idle_rpm = 700.0
	zero_to_hundred = 7.0
	top_speed_kmh = 235

	transmission = "Four wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"

	# Sure-footed four-wheel drive V6, happy in the wet and never nervous
	turn_speed = 2.56
	brake_strength = 12.2
	lateral_friction = 1.08

	gear_count = 5
	gear_ratios = [3.42, 2.14, 1.45, 1.03, 0.77]
	shift_up_rpm = 6500
	shift_down_rpm = 2300

	apply_stats()
