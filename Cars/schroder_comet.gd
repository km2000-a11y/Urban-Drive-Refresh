extends CarController

# 1997 Porsche 911 Carrera Targa (993): 3.6 L flat-six behind the rear axle, 6-speed manual, rear-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Schroder Comet"
var country := "Germany"
var engine := "H6 3.6L"
var weight_kg := 1400
var zero_to_hundred_display := 5.5

func _ready():
	# GAMEPLAY STATS
	mass = 1400.0
	horsepower = 285
	max_rpm = 6700.0
	idle_rpm = 800.0
	zero_to_hundred = 5.5
	top_speed_kmh = 267

	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "MacPherson"

	# Engine in the tail: bites hard out of corners, and the back comes round if you lift mid-bend
	turn_speed = 2.72
	brake_strength = 14.5
	lateral_friction = 1.10

	gear_count = 6
	gear_ratios = [3.82, 2.15, 1.56, 1.24, 1.03, 0.82]
	shift_up_rpm = 6400
	shift_down_rpm = 2500

	apply_stats()
