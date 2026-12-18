extends Node
## Web-only lighter graphics (autoload "WebPerformance").
## The browser runs the game on one thread through WebGL, so effects that are cheap
## on desktop cost real frame time there. Engine-level web settings live in
## project.godot as ".web" overrides; this handles what is set per scene.

const WEB_SHADOW_DISTANCE := 90.0


func _ready() -> void:
	if not OS.has_feature("web"):
		set_process(false)
		return
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node is WorldEnvironment:
		# Wait a frame so the scene's own setup has run.
		_lighten_environment.call_deferred(node)
	elif node is DirectionalLight3D:
		_lighten_sun.call_deferred(node)


func _lighten_environment(we: WorldEnvironment) -> void:
	if not is_instance_valid(we) or we.environment == null:
		return
	# Glow is several full-screen blur passes per frame.
	we.environment.glow_enabled = false


func _lighten_sun(sun: DirectionalLight3D) -> void:
	if not is_instance_valid(sun):
		return
	sun.directional_shadow_max_distance = minf(sun.directional_shadow_max_distance, WEB_SHADOW_DISTANCE)
	sun.shadow_blur = 0.0
