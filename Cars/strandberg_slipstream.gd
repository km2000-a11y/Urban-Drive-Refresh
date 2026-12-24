extends CarController

# 2006 Saab 9-5 Aero SportCombi: 2.3 L turbo four, 5-speed manual, front-wheel drive.

# COSMETIC INFO (UI only)
var def_car_name := "Strandberg Slipstream"
var country := "Sweden"
var engine := "L4 2.3L Turbo"
var weight_kg := 1655
var zero_to_hundred_display := 7.2

func _ready():
	# GAMEPLAY STATS
	mass = 1655.0
	horsepower = 260
	max_rpm = 6000.0
	idle_rpm = 800.0
	zero_to_hundred = 7.9   # tuned so the measured sprint matches the display figure
	top_speed_kmh = 245

	transmission = "Front wheel drive"
	has_turbo = true

	# Big, comfy turbo wagon: huge mid-range shove, tidy but nose-led
	turn_speed = 2.48
	brake_strength = 12.0
	lateral_friction = 1.01

	gear_count = 5
	gear_ratios = [3.38, 1.76, 1.18, 0.89, 0.70]
	shift_up_rpm = 5700
	shift_down_rpm = 2700

	apply_stats()
