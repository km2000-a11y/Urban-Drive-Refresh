extends CarController

# 1973 Jaguar E-Type V12: 5.3 L V12, 4-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Classico"
var country := "UK"
var engine := "V12 5.3L"
var weight_kg := 1520
var zero_to_hundred_display := 6.8

func _ready():
	# GAMEPLAY STATS
	mass = 1520.0
	horsepower = 272
	max_rpm = 6000.0
	idle_rpm = 700.0
	zero_to_hundred = 6.8
	top_speed_kmh = 235

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Double wishbone"

	# Long nose, soft springs, thin tyres: smooth and fast, asks for early braking
	turn_speed = 2.45
	brake_strength = 10.8
	lateral_friction = 0.98

	gear_count = 4
	gear_ratios = [2.93, 1.90, 1.39, 1.00]
	shift_up_rpm = 5700
	shift_down_rpm = 2100

	apply_stats()
