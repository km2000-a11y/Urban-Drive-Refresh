extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Kestrel Seabird"
var country := "UK"
var engine := "L4 1.8L"
var weight_kg := 935
var zero_to_hundred_display := 4.30

func _ready():
	# GAMEPLAY STATS
	mass = 875.0
	horsepower = 192
	max_rpm = 8000.0
	zero_to_hundred = 5.2
	top_speed_kmh = 246
	turn_speed = 3.6
	brake_strength = 22.0
	lateral_friction = 1.26
	transmission = "Rear wheel drive"
	gearbox = "Manual"
	suspension = "Double wishbone"

	

	apply_stats()
	
	print("Child READY loaded:", def_car_name)
