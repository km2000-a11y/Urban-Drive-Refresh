extends CarController

# 2006 Volvo XC90 V8: 4.4 L V8, 6-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Strandberg Haymaker"
var country := "Sweden"
var engine := "V8 4.4L"
var weight_kg := 2180
var zero_to_hundred_display := 6.9

func _ready():
	# GAMEPLAY STATS
	mass = 2180.0
	horsepower = 315
	max_rpm = 6500.0
	idle_rpm = 650.0
	zero_to_hundred = 6.7
	top_speed_kmh = 235

	transmission = "Four wheel drive"
	gearbox = "Automatic"
	suspension = "MacPherson"

	# Tall and heavy: grips everywhere and shoves smaller cars aside, but needs early braking
	turn_speed = 2.15
	brake_strength = 12.4
	lateral_friction = 1.02

	# 6-speed automatic
	gear_count = 6
	gear_ratios = [4.15, 2.37, 1.56, 1.16, 0.86, 0.69]
	shift_up_rpm = 6000
	shift_down_rpm = 2200

	apply_stats()
