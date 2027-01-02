extends CarController

# 2006 Pontiac GTO: 6.0 L LS2 V8, 6-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Mir Cars Sunstrike"
var country := "UAE"
var engine := "V8 6.0L"
var weight_kg := 1690
var zero_to_hundred_display := 5.0

func _ready():
	# GAMEPLAY STATS
	mass = 1690.0
	horsepower = 400
	max_rpm = 6500.0
	idle_rpm = 650.0
	zero_to_hundred = 5.0
	top_speed_kmh = 255

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"

	# Big, quiet coupe with a truckload of torque: stable, but the throttle moves the tail
	turn_speed = 2.48
	brake_strength = 12.8
	lateral_friction = 1.05

	gear_count = 6
	gear_ratios = [2.97, 2.07, 1.43, 1.00, 0.84, 0.57]
	shift_up_rpm = 6100
	shift_down_rpm = 2100

	apply_stats()
