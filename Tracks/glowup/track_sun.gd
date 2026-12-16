extends DirectionalLight3D
## Each track brings its own sun (angle, colour, shadows) to match its sky.
## Any other sun in the scene (e.g. the default one in main.tscn) is switched off
## so the lighting isn't doubled.
func _ready() -> void:
	await get_tree().process_frame
	for n in get_tree().root.find_children("*", "DirectionalLight3D", true, false):
		if n != self and not is_ancestor_of(n):
			n.visible = false
