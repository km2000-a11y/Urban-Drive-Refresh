extends Node
## Lighter graphics (autoload "WebPerformance"), so the game runs on weak laptops.
## Engine-level settings live in project.godot; this handles what is set per scene.
##   Everywhere: the sun's shadows stop at SHADOW_DISTANCE. The shadow map then covers
##     less ground, so the shadows near the car are sharper as well as cheaper.
##   Web only: glow off and hard shadow edges. The browser runs everything on one
##     thread through WebGL; on desktop these cost under half a millisecond and are
##     kept for the look (neon glow in New York and Las Vegas).

const SHADOW_DISTANCE := 90.0


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node is WorldEnvironment:
		# Wait a frame so the scene's own setup has run.
		_lighten_environment.call_deferred(node)
	elif node is DirectionalLight3D:
		_lighten_sun.call_deferred(node)


func _lighten_environment(we: WorldEnvironment) -> void:
	if not OS.has_feature("web") or not is_instance_valid(we) or we.environment == null:
		return
	# Glow is several full-screen blur passes per frame.
	we.environment.glow_enabled = false


func _lighten_sun(sun: DirectionalLight3D) -> void:
	if not is_instance_valid(sun):
		return
	sun.directional_shadow_max_distance = minf(sun.directional_shadow_max_distance, SHADOW_DISTANCE)
	if OS.has_feature("web"):
		sun.shadow_blur = 0.0
