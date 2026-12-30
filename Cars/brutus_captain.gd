extends CarController

# 2004 Lincoln Aviator: 4.6 L DOHC V8 (32 valves), 5-speed automatic, four-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Brutus Captain"
var country := "USA"
var engine := "V8 4.6L"
var weight_kg := 2240
var zero_to_hundred_display := 7.8

func _ready():
	# GAMEPLAY STATS
	mass = 2240.0
	horsepower = 302
	max_rpm = 6200.0
	idle_rpm = 650.0
	zero_to_hundred = 6.8
	top_speed_kmh = 225

	transmission = "Four wheel drive"

	# The biggest thing in its class: shoves smaller cars aside, but needs early braking
	turn_speed = 2.10
	brake_strength = 12.0
	lateral_friction = 1.01

	# 5-speed automatic
	gear_count = 5
	gear_ratios = [3.25, 2.44, 1.55, 1.0, 0.75]
	shift_up_rpm = 5900
	shift_down_rpm = 2200

	apply_stats()
