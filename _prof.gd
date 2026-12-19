extends Node
var t := 0.0
var track := "NewYork"
const NAMES := ["base", "glow_off", "hard_shadows", "shadow_90m", "scale_0.8", "all_web"]
var acc := {}
var cnt := {}
var cur := -1
var seg_t := 0.0
var env: Environment
var sun: DirectionalLight3D
var orig := {}
func _ready():
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: track = args[0]
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	GameMode.game_mode = "Quick Race"
	Modes.mode = "Normal Race"
	Cars.selected_car = "res://Cars/ml_55.tscn"
	Cars.selected_car_name = "Kronstadt Atrocity"
	Cars.selected_class = "urban"
	TrackName.track_name = track
	add_child(load("res://Race/main.tscn").instantiate())
	for n in NAMES: acc[n] = 0.0; cnt[n] = 0
func _apply(i: int):
	env.glow_enabled = orig.glow
	sun.shadow_blur = orig.blur
	sun.directional_shadow_max_distance = orig.dist
	RenderingServer.directional_soft_shadow_filter_set_quality(orig.soft)
	get_viewport().scaling_3d_scale = orig.scale
	var n: String = NAMES[i]
	if n == "glow_off" or n == "all_web": env.glow_enabled = false
	if n == "hard_shadows" or n == "all_web":
		sun.shadow_blur = 0.0
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD)
	if n == "shadow_90m" or n == "all_web": sun.directional_shadow_max_distance = 90.0
	if n == "scale_0.8" or n == "all_web": get_viewport().scaling_3d_scale = 0.8
func _process(d):
	t += d
	if t < 7.0: return
	if env == null:
		var we := get_tree().root.find_children("*", "WorldEnvironment", true, false)
		env = (we[0] as WorldEnvironment).environment
		sun = get_tree().root.find_children("*", "DirectionalLight3D", true, false)[0]
		orig = {"glow": env.glow_enabled, "blur": sun.shadow_blur, "dist": sun.directional_shadow_max_distance,
			"soft": ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality"),
			"scale": get_viewport().scaling_3d_scale}
		printerr("PROF orig ", orig)
	seg_t += d
	if cur < 0 or seg_t > 3.0:
		cur = (cur + 1) % NAMES.size(); seg_t = 0.0; _apply(cur)
		if t > 7.0 + 3.0 * NAMES.size() * 3: _done()
		return
	if seg_t > 0.6:
		acc[NAMES[cur]] += d; cnt[NAMES[cur]] += 1
func _done():
	var s := "PROF %s" % track
	for n in NAMES: s += "  %s=%.2fms" % [n, 1000.0 * acc[n] / maxi(cnt[n], 1)]
	printerr(s)
	get_tree().quit()
