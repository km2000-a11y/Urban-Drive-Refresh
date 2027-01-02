extends CarController

# 2005 Dodge Ram SRT-10 Quad Cab: 8.3 L V10, 4-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Monstertruck"
var country := "USA"
var engine := "V10 8.3L"
var weight_kg := 2548
var zero_to_hundred_display := 5.6

func _ready():
	# GAMEPLAY STATS
	mass = 2548.0
	horsepower = 500
	max_rpm = 6000.0
	idle_rpm = 650.0
	zero_to_hundred = 5.6
	top_speed_kmh = 237

	transmission = "Rear wheel drive"
	gearbox = "Automatic"
	suspension = "Solid axle"

	# Lowered V10 pickup on 22s: huge torque on a light tail, slow to turn
	turn_speed = 2.08
	brake_strength = 11.6
	lateral_friction = 0.98

	gear_count = 4
	gear_ratios = [2.45, 1.45, 1.00, 0.69]
	shift_up_rpm = 5600
	shift_down_rpm = 1900

	apply_stats()
