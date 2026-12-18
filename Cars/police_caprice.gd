
extends PoliceController

var is_cop := true

func _ready() -> void:

	super()

	is_cop = true
	car_name = "Interceptor"

	driver_name = "Police"

	top_speed_kmh = 265.0
	zero_to_hundred = 5.0
	mass = 2050.0

	apply_stats()
