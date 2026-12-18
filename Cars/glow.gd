extends MeshInstance3D

func _ready() -> void:
	var light := OmniLight3D.new()

	light.light_energy =  1.0
	light.omni_range = 2.5
	light.light_color = Color(1.0, 0.95, 0.85)

	add_child(light)

	light.position = Vector3.ZERO
