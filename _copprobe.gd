extends Node
# args: -- <track> <car_name> <seconds>
var args := OS.get_cmdline_user_args()
var runner := false
var t := 0.0
var started := false
var rec := {}
var busted_at := -1.0
var max_bust := 0.0
var close_any := 0.0
var close10_any := 0.0
var dist_sum := 0.0
var n_samples := 0
func _ready():
	if not runner:
		var r = load("res://_copprobe.gd").new(); r.runner = true
		get_tree().root.add_child.call_deferred(r)
		set_physics_process(false)
		return
	TrackName.track_name = args[0]
	Cars.selected_car_name = args[1]
	Cars.selected_car = Cars.car_scene_paths[args[1]]
	GameMode.game_mode = "Quick Race"
	Modes.mode = "Cop Chase"
	get_tree().change_scene_to_file.call_deferred("res://Race/main.tscn")
	CopChaseManager.busted.connect(func(): if busted_at < 0.0: busted_at = t)
func _physics_process(delta):
	var m = CopChaseManager
	var p = m.player_car
	if p == null or not is_instance_valid(p): return
	t += delta
	if not started and t > 1.0:
		started = true
		p.is_ai = true
	if not started or not m.chase_active: 
		if busted_at >= 0.0 or (started and t > 8.0 and not m.chase_active): _finish()
		return
	max_bust = maxf(max_bust, m.bust_time)
	# The fugitive drives like a player: it doesn't give way to cops.
	for c in m.cop_cars:
		if is_instance_valid(c) and c.is_in_group("cars"): c.remove_from_group("cars")
	var nearest := INF
	for c in m.cop_cars:
		if not is_instance_valid(c) or c.parked: continue
		if not rec.has(c): rec[c] = {"born": t, "hits": 0, "un": 0, "contacts": 0, "close": 0.0, "wb": false, "wu": false, "cc": 0.0}
		var r = rec[c]
		var d: float = c.global_position.distance_to(p.global_position)
		nearest = minf(nearest, d)
		if d < 15.0: r.close += delta
		if c.was_wall_blocked and not r.wb: r.hits += 1
		r.wb = c.was_wall_blocked
		var u: bool = c.unstucking or (c.get("_nav") != null and c._nav._unstuck_left > 0.0)
		if u and not r.wu: r.un += 1
		r.wu = u
		if c._contact_cooldown > r.cc + 0.5: r.contacts += 1
		r.cc = c._contact_cooldown
	if nearest < 15.0: close_any += delta
	if nearest < 8.0: close10_any += delta
	if nearest < INF: dist_sum += minf(nearest, 200.0); n_samples += 1
	if t > float(args[2]): _finish()
func _finish():
	var h := 0; var u := 0; var c := 0; var life := 0.0
	for k in rec:
		h += rec[k].hits; u += rec[k].un; c += rec[k].contacts; life += (t - rec[k].born)
	print("COP %s cops %d copseconds %.0f wallhits %d (%.2f/min) unstuck %d (%.2f/min) contacts %d | nearest<15m %.0f%% <8m %.0f%% mean nearest %.0fm | max bust %.1f busted %s laps %.2f" % [
		args[0], rec.size(), life, h, h / maxf(life / 60.0, 0.01), u, u / maxf(life / 60.0, 0.01), c,
		100.0 * close_any / maxf(t - 1.0, 1.0), 100.0 * close10_any / maxf(t - 1.0, 1.0), dist_sum / maxi(n_samples, 1), max_bust,
		("%.0fs" % busted_at) if busted_at >= 0.0 else "no", float(CopChaseManager.player_car.progress_steps) / CopChaseManager.player_car.waypoints.size()])
	get_tree().quit()
