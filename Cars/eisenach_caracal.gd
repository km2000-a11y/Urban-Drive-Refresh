extends CarController

# 2004 BMW 530d Touring (E61): 3.0 L turbo-diesel straight six, 6-speed automatic, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Eisenach Caracal"
var country := "Germany"
var engine := "L6 3.0L TD"
var weight_kg := 1760
var zero_to_hundred_display := 7.4

func _ready():
	# GAMEPLAY STATS
	mass = 1760.0
	horsepower = 218
	max_rpm = 4600.0
	idle_rpm = 700.0
	zero_to_hundred = 8.6   # tuned so the measured sprint matches the display figure
	top_speed_kmh = 241

	transmission = "Rear wheel drive"
	has_turbo = true
	is_diesel = true

	# Balanced rear-drive wagon that surfs on diesel torque
	turn_speed = 2.52
	brake_strength = 12.8
	lateral_friction = 1.05

	gear_count = 6
	gear_ratios = [4.17, 2.34, 1.52, 1.14, 0.87, 0.69]
	shift_up_rpm = 4200
	shift_down_rpm = 1600

	apply_stats()
