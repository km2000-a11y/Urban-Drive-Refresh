extends PoliceController

# Every police car in Cop Chase uses this script. Each car scene sets its own numbers below,
# and Modes/cop_chase_manager.gd picks the scene that belongs to the track.

@export var police_car_name: String = "Brutus Sheriff"
@export var police_top_speed: float = 265.0
@export var police_zero_to_hundred: float = 5.0
@export var police_mass: float = 2050.0

var is_cop := true


func _ready() -> void:

	super()

	car_name = police_car_name
	driver_name = "Police"

	top_speed_kmh = police_top_speed
	zero_to_hundred = police_zero_to_hundred
	mass = police_mass

	apply_stats()
