extends Node
# args: -- <track> <car_name> <difficulty> <seconds> <player_parked 0/1>
var args := OS.get_cmdline_user_args()
var t := 0.0
var started := false
var reasons := {}
func _why(c) -> void:
	var ai = c.ai
	if ai == null or ai._follow_cap_ms > 1.0e8 or c.current_speed > 80.0: return
	var fwd: Vector3 = -c.global_basis.z; fwd.y = 0; fwd = fwd.normalized()
	var rt: Vector3 = c.global_basis.x; rt.y = 0; rt = rt.normalized()
	var b = ai._find_blocker(fwd, rt)
	if b.is_empty(): return
	var k := ""
	if ai._side != 0.0: k = "passing"
	elif ai._hold_timer > 0.0: k = "hold"
	elif ai._pass_corner_dist <= 45.0: k = "corner<45"
	else:
		var ok := []
		for sd in [-1.0, 1.0]:
			ok.append(("room" if ai._room(sd) > 4.5 else "NOroom") + "/" + ("free" if ai._lane_free(sd, fwd, rt) else "TAKEN"))
		k = "L:%s R:%s" % ok
	reasons[k] = reasons.get(k, 0) + 1
var rec := {}   # car -> {laps:[times], hits, unstucks, wasblk, wasun}
var runner := false
func _ready():
	if not runner:
		var r = load("res://_aiprobe.gd").new(); r.runner = true
		get_tree().root.add_child.call_deferred(r)
		set_physics_process(false)
		return
	TrackName.track_name = args[0]
	Cars.selected_car_name = args[1]
	Cars.selected_car = Cars.car_scene_paths[args[1]]
	Cars.selected_class = ""
	Global.ai_difficulty = int(args[2])
	GameMode.game_mode = "Quick Race"
	Modes.mode = "Normal Race"
	seed(12345)
	get_tree().change_scene_to_file.call_deferred("res://Race/main.tscn")
var f := 0
func _physics_process(delta):
	var m = NormalRaceManager
	f += 1
	pass
	if m.player_car == null or not is_instance_valid(m.player_car): return
	if not started:
		if m.player_car.can_move if "can_move" in m.player_car else false:
			pass
	t += delta
	if t > 0.5 and args.size() > 5 and args[5] == "notraffic":
		var d = get_tree().current_scene.get_node_or_null("TrafficDirector")
		if d:
			for tc in d.cars:
				if is_instance_valid(tc): tc.queue_free()
			d.queue_free()
	if not started and t > 1.0:
		started = true
		m.total_laps = 99
		if args[4] == "0":
			m.player_car.is_ai = true
	if not started: return
	for c in [m.player_car] + Array(m.ai_cars):
		if not is_instance_valid(c): continue
		if not rec.has(c): rec[c] = {"laps": [], "lapn": -1, "hits": 0, "un": 0, "wb": false, "wu": false, "top": 0.0}
		var r = rec[c]
		var ln: int = m.car_laps.get(c, -1)
		if ln != r.lapn:
			r.lapn = ln; r.laps.append(t)
		if c.was_wall_blocked and not r.wb: r.hits += 1
		r.wb = c.was_wall_blocked
		if c.ai:
			var u: bool = c.ai._unstuck_left > 0.0
			if u and not r.wu: r.un += 1
			r.wu = u
		r.top = maxf(r.top, c.current_speed)
		_why(c)
	if false:
		var line := "T%5.0f " % t
		for c in rec:
			line += "%s:%3.0fkm/%5.1f%s " % [c.scene_file_path.get_file().left(5), c.current_speed, c.get_race_progress(), ("U" if c.ai and c.ai._unstuck_left > 0.0 else "")]
		print(line)
		if false:
			for c in rec:
				if c.ai and c.current_speed < 45.0:
					var sp = c.get_world_3d().direct_space_state
					var fwd = -c.global_basis.z
					var hit = sp.intersect_ray(PhysicsRayQueryParameters3D.create(c.global_position + Vector3.UP * 0.7 + fwd * 2.6, c.global_position + Vector3.UP * 0.7 + fwd * 30.0, 0xFFFFFFFF, [c.get_rid()]))
					print("  STUCK %s pos %s fwd %s | %s | follow %.1f threat %.1f wallcap %.1f emerg %s blk %s | ahead: %s" % [c.scene_file_path.get_file(), c.global_position.snapped(Vector3.ONE * 0.1), fwd.snapped(Vector3.ONE * 0.01), c.ai.debug_state(), c.ai._follow_cap_ms, c.ai._threat_cap_ms, c.ai._wall_cap_ms(), c.ai._emergency, c.was_wall_blocked, (str(hit.collider.name) + " @" + str(snappedf(hit.position.distance_to(c.global_position), 0.1))) if hit else "clear"])
					for o in c.ai._neigh:
						if not is_instance_valid(o): continue
						var rel: Vector3 = o.global_position - c.global_position
						if rel.length() < 50.0: print("    nb %s %s ai=%s spd=%s fwd %.1f lat %.1f gw %s groups %s" % [o.name, o.scene_file_path.get_file(), o.get("is_ai"), o.get("current_speed"), rel.dot(fwd), rel.dot(c.global_basis.x), c.ai._gives_way_to(o), o.get_groups()])
	if t > float(args[3]):
		var laptimes := []
		var tot_h := 0; var tot_u := 0
		for c in rec:
			var r = rec[c]
			var lt := []
			for i in range(1, r.laps.size()):
				lt.append(r.laps[i] - r.laps[i-1])
			tot_h += r.hits; tot_u += r.un
			var who: String = ("P " if c == m.player_car else "A ") + c.scene_file_path.get_file()
			print("CAR %-24s best %5.1f cross %s laps %.2f hits %d unstuck %d top %.0f" % [who, (lt.min() if lt.size() else -1.0), str(r.laps.map(func(x): return snappedf(x, 0.1))), float(c.progress_steps) / c.waypoints.size(), r.hits, r.un, r.top])
		var ks = reasons.keys(); ks.sort_custom(func(a, b): return reasons[a] > reasons[b])
		for k in ks: print("WHY %6d %s" % [reasons[k], k])
		print("SUM hits %d unstuck %d" % [tot_h, tot_u])
		get_tree().quit()
