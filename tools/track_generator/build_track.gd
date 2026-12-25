extends SceneTree
## Builds a complete, raceable track scene from a centre line.
## godot --headless --path . -s build_track.gd -- <Miami|Paris|USASpeedway|London|...>
const OUT := "res://Tracks/"

var cfg := {
	"Miami": {"file": "miami", "width": 13.0, "wall_h": 1.1, "theme": "miami",
		"pts": [[0, 0], [0, -420], [30, -520], [140, -560], [300, -560], [330, -520], [330, -380], [430, -300], [520, -300],
				[560, -240], [560, -40], [520, 20], [380, 20], [330, 70], [330, 160], [290, 210], [60, 210], [0, 150]]},
	"Paris": {"file": "paris", "width": 14.0, "wall_h": 1.0, "theme": "paris", "arch_at": [50, -620],
		"pts": [[0, 0], [0, -520], [-35, -600], [-10, -680], [60, -700], [125, -660], [135, -590], [100, -540],
				[140, -470], [260, -430], [420, -430], [520, -380], [560, -280], [560, -100], [500, 20], [360, 80], [140, 80], [30, 60]]},
	"USASpeedway": {"file": "usa_speedway", "width": 19.0, "wall_h": 1.3, "oval": true, "theme": "speedway"},
	# your existing tracks: same routes (from your original waypoints), rebuilt from scratch
	"AbuDhabi":      {"file": "abu_dhabi",      "width": 13.0, "wall_h": 1.1, "route": true, "theme": "abudhabi"},
	"BogotaAirport": {"file": "bogota_airport", "width": 12.0, "wall_h": 1.0, "route": true, "theme": "airport",
		"pts": [[0, 0], [0, -900], [70, -990], [210, -1010], [280, -950], [280, -640], [360, -560], [360, -330], [280, -250], [280, 60], [210, 130], [70, 130]]},
	"Chernobyl":     {"file": "chernobyl",      "width": 12.0, "wall_h": 1.0, "route": true, "theme": "chernobyl"},
	"LasVegas":      {"file": "las_vegas",      "width": 13.0, "wall_h": 1.1, "route": true, "theme": "vegas"},
	"NewYork":       {"file": "new_york",       "width": 12.0, "wall_h": 1.0, "route": true, "theme": "newyork"},
	"Split":         {"file": "split",          "width": 12.0, "wall_h": 1.0, "route": true, "theme": "split"},
	# along the river, through the city, over the towered bridge, back past the wheel and over the clock tower bridge
	"London":        {"file": "london",         "width": 13.0, "wall_h": 1.0, "route": true, "theme": "london", "corner_r": 42.0,
		"pts": [[-620, 540], [-620, 380], [-545, 290], [-465, 90], [-255, -66], [40, -78], [40, -330], [180, -400], [420, -400], [540, -300], [540, -150],
				[440, -90], [440, 190], [320, 190], [220, 98], [-185, 90], [-290, 200], [-290, 540]],
		"river": [[-450, 2500], [-450, 1400], [-450, 700], [-450, 350], [-390, 130], [-220, 12], [100, 8], [450, 10], [900, 40], [2500, 40]],
		"tower_bridge": [440, 10], "radar_at": [-20, -76]},
}
var props
var rng := RandomNumberGenerator.new()
var _bank := []
var _W := 12.0
## road surface height at sample i, lateral offset lat (+ = right/outside)
func _surf_y(i: int, lat: float) -> float:
	var hb: float = tan(_bank[i]) * _W * 0.5
	return clampf((lat + _W * 0.5) / _W, 0.0, 1.0) * 2.0 * hb

func _init(): call_deferred("_go")
func _go():
	var name: String = OS.get_cmdline_user_args()[0]
	var c: Dictionary = cfg[name]
	rng.seed = name.hash()
	var center: Array
	if c.get("oval", false):
		center = _oval_centerline()
	elif c.get("route", false):
		var routes = JSON.parse_string(FileAccess.get_file_as_string("res://tools/track_generator/track_routes.json"))
		var rp: Array = c["pts"] if c.has("pts") else routes[name]
		center = _filleted(_rdp_closed(rp, 7.0), float(c["width"]), float(c.get("corner_r", 30.0)))
		center = _start_on_longest_straight(center)
	else:
		center = _spline(c["pts"], 2.0)
	var n := center.size()
	# per-sample frames
	var tang := []; var right := []; var bank := []
	for i in n:
		var a: Vector3 = center[(i - 1 + n) % n]; var b: Vector3 = center[(i + 1) % n]
		var t := (b - a); t.y = 0; t = t.normalized()
		tang.append(t)
		right.append(t.cross(Vector3.UP).normalized())
	# banking (speedway): from curvature
	for i in n:
		var bk := 0.0
		if c.get("oval", false):
			var t0: Vector3 = tang[(i - 6 + n) % n]; var t1: Vector3 = tang[(i + 6) % n]
			var k := absf(t0.signed_angle_to(t1, Vector3.UP)) / 24.0     # curvature (1/m)
			bk = deg_to_rad(5.0) + deg_to_rad(15.0) * clampf((k - 0.0045) / 0.002, 0.0, 1.0)
		# Banking is off: your car physics treats sloped road as a wall. Set BANKED=1 to build it banked.
		if OS.get_environment("BANKED") != "1": bk = 0.0
		bank.append(bk)
	var W: float = c["width"]
	_bank = bank; _W = W
	_road_line = center
	if c.has("river"): _make_river(c["river"])
	var root := Node3D.new(); root.name = name
	var dir := OUT + "gen_" + str(c["file"])
	DirAccess.make_dir_recursive_absolute(dir)

	# ---------------- road surface + walls (with collision)
	var road := SurfaceTool.new(); road.begin(Mesh.PRIMITIVE_TRIANGLES)
	var walls := SurfaceTool.new(); walls.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kerbs := SurfaceTool.new(); kerbs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edges := []   # [left, right] road edge points
	for i in n:
		var p: Vector3 = center[i]; var r: Vector3 = right[i]
		var hb: float = tan(bank[i]) * W * 0.5
		var turn_dir := 1.0
		if c.get("oval", false):
			# bank so the OUTSIDE of the turn is high (left = inside for a counter-clockwise oval)
			turn_dir = 1.0
		# inside edge stays at ground level, the outside edge is raised (like a real banked oval)
		edges.append([p - r * W * 0.5, p + r * W * 0.5 + Vector3.UP * (2.0 * hb * turn_dir)])
	for i in n:
		var j := (i + 1) % n
		var l0: Vector3 = edges[i][0]; var r0: Vector3 = edges[i][1]; var l1: Vector3 = edges[j][0]; var r1: Vector3 = edges[j][1]
		_quad(road, l0, r0, r1, l1, Color(1, 1, 1))
		# walls on both sides
		for sd in [0, 1]:
			var e0: Vector3 = edges[i][sd]; var e1: Vector3 = edges[j][sd]
			var out0: Vector3 = right[i] * (1.0 if sd == 1 else -1.0); var out1: Vector3 = right[j] * (1.0 if sd == 1 else -1.0)
			var h: float = c["wall_h"]
			var a0 := e0 + out0 * 0.3; var a1 := e1 + out1 * 0.3
			var b0 := a0 + out0 * 0.6; var b1 := a1 + out1 * 0.6
			var up := Vector3.UP * h
			var wc := Color(0.86, 0.86, 0.84) if (i / 6) % 2 == 0 or c["theme"] == "speedway" else Color(0.80, 0.16, 0.14)
			if c["theme"] == "paris": wc = Color(0.82, 0.80, 0.74)
			if c["theme"] == "london": wc = Color(0.70, 0.68, 0.62)
			if sd == 1:
				_quad(walls, a0, a1, a1 + up, a0 + up, wc)            # road-facing side
				_quad(walls, a0 + up, a1 + up, b1 + up, b0 + up, wc)  # top
				_quad(walls, b0, b0 + up, b1 + up, b1, wc.darkened(0.2))
			else:
				_quad(walls, a0, a0 + up, a1 + up, a1, wc)
				_quad(walls, a0 + up, b0 + up, b1 + up, a1 + up, wc)
				_quad(walls, b0, b1, b1 + up, b0 + up, wc.darkened(0.2))
			# kerb stripe along the edge (decoration)
			var kc := Color(0.85, 0.12, 0.10) if (i / 3) % 2 == 0 else Color(0.95, 0.95, 0.95)
			var k0 := e0 + Vector3.UP * 0.03; var k1 := e1 + Vector3.UP * 0.03
			var ki0 := k0 - out0 * 0.9; var ki1 := k1 - out1 * 0.9
			if sd == 1: _quad(kerbs, ki0, k0, k1, ki1, kc)
			else: _quad(kerbs, k0, ki0, ki1, k1, kc)
	var road_mesh := ArrayMesh.new(); road.generate_normals(); road.commit(road_mesh)
	road_mesh.surface_set_material(0, _mat(Color(0.20, 0.20, 0.22), 0.92))
	var wall_mesh := ArrayMesh.new(); walls.generate_normals(); walls.commit(wall_mesh)
	wall_mesh.surface_set_material(0, _vmat())
	var kerb_mesh := ArrayMesh.new(); kerbs.generate_normals(); kerbs.commit(kerb_mesh)
	kerb_mesh.surface_set_material(0, _vmat())
	_save(road_mesh, dir + "/road.res"); _save(wall_mesh, dir + "/walls.res"); _save(kerb_mesh, dir + "/kerbs.res")
	var road_shape := road_mesh.create_trimesh_shape(); _save(road_shape, dir + "/road_shape.res")
	var wall_shape := wall_mesh.create_trimesh_shape(); _save(wall_shape, dir + "/walls_shape.res")
	var sb := StaticBody3D.new(); sb.name = "TrackSurface"; root.add_child(sb)
	_mi(sb, "Road", load(dir + "/road.res"))
	_mi(sb, "Walls", load(dir + "/walls.res"))
	_mi(sb, "Kerbs", load(dir + "/kerbs.res"))
	var cs1 := CollisionShape3D.new(); cs1.name = "RoadCollision"; cs1.shape = load(dir + "/road_shape.res"); sb.add_child(cs1)
	var cs2 := CollisionShape3D.new(); cs2.name = "WallCollision"; cs2.shape = load(dir + "/walls_shape.res"); sb.add_child(cs2)
	# ground plane (with collision, just below the road)
	var gb := StaticBody3D.new(); gb.name = "Ground"; root.add_child(gb)
	var gm := PlaneMesh.new(); gm.size = Vector2(5000, 5000)
	var gcol: Color = {"miami": Color(0.62, 0.58, 0.50), "paris": Color(0.42, 0.44, 0.40), "speedway": Color(0.22, 0.36, 0.16),
		"abudhabi": Color(0.78, 0.68, 0.52), "airport": Color(0.40, 0.46, 0.34), "chernobyl": Color(0.34, 0.38, 0.28),
		"vegas": Color(0.36, 0.30, 0.26), "newyork": Color(0.38, 0.38, 0.40), "split": Color(0.62, 0.60, 0.52), "london": Color(0.27, 0.28, 0.27)}[c["theme"]]
	gm.material = _mat(gcol, 0.95)
	if c.has("river"):
		_river_ground(gb, dir, gcol)
	else:
		var gmi := MeshInstance3D.new(); gmi.name = "GroundMesh"; gmi.mesh = gm; gmi.position.y = -0.06; gb.add_child(gmi)
	var gcs := CollisionShape3D.new(); var gbox := BoxShape3D.new(); gbox.size = Vector3(5000, 1, 5000); gcs.shape = gbox; gcs.position.y = -0.56; gb.add_child(gcs)

	# ---------------- racing nodes
	var wps := Node3D.new(); wps.name = "Waypoints"; root.add_child(wps)
	var step := 10                      # samples are 2 m apart -> a waypoint every 20 m
	var k := 1
	var start_i := 0
	for i in range(start_i + 8, start_i + n + 8, step):
		var ii := i % n
		var w := Node3D.new(); w.name = "WP%d" % k; k += 1
		var p: Vector3 = (edges[ii][0] + edges[ii][1]) * 0.5
		w.transform = Transform3D(_face(tang[ii]), p)
		wps.add_child(w)
	var sp := Node3D.new(); sp.name = "SpawnPoint"; root.add_child(sp)
	var s0: Vector3 = center[0]
	sp.transform = Transform3D(_face(tang[0]), s0 + Vector3.UP * 0.6)
	for g in 7:
		var row := (g + 1) / 2
		var col := -1.0 if (g + 1) % 2 == 1 else 1.0
		if g == 0: col = 1.0
		var ai := Node3D.new(); ai.name = "AISpawnPoint%d" % (g + 1)
		var back: Vector3 = tang[0] * (-8.0 * row - (0.0 if g == 0 else 0.0))
		var lat: Vector3 = right[0] * (3.2 * col if g > 0 else 3.2)
		if g == 0: back = Vector3.ZERO
		var lat_off := (3.2 * col) if g > 0 else 3.2
		ai.transform = Transform3D(_face(tang[0]), s0 + back + lat + Vector3.UP * (0.6 + _surf_y(0, lat_off)))
		root.add_child(ai)
	# player spawn sits on the left of row 0
	sp.position = s0 - right[0] * 3.2 + Vector3.UP * (0.6 + _surf_y(0, -3.2))
	# lap line just behind the grid: the first crossing comes after a full lap, like your other tracks
	var li := (n - 25) % n
	var lap := Area3D.new(); lap.name = "LapLine"; root.add_child(lap)
	lap.transform = Transform3D(_face(tang[li]), center[li] + Vector3.UP * 1.0)
	lap.set_script(load("res://Tracks/lap_line.gd"))
	lap.body_entered.connect(Callable(lap, "_on_body_entered"), CONNECT_PERSIST)   # saved with the scene
	var lcs := CollisionShape3D.new(); lcs.name = "CollisionShape3D"; var lbox := BoxShape3D.new(); lbox.size = Vector3(W + 2.0, 3.0, 2.0); lcs.shape = lbox; lap.add_child(lcs)
	# checkered start line (decoration)
	var chk := SurfaceTool.new(); chk.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cells := int(W / 1.0)
	for cx in cells:
		for cy in 2:
			var col2 := Color(0.95, 0.95, 0.95) if (cx + cy) % 2 == 0 else Color(0.05, 0.05, 0.05)
			var o: Vector3 = edges[li][0] + right[li] * (cx + 0.0) + tang[li] * (cy - 1.0) + Vector3.UP * (0.035 + tan(bank[li]) * 0.0)
			_quad(chk, o, o + right[li], o + right[li] + tang[li], o + tang[li], col2)
	var chk_mesh := ArrayMesh.new(); chk.generate_normals(); chk.commit(chk_mesh); chk_mesh.surface_set_material(0, _vmat())
	_save(chk_mesh, dir + "/start_line.res"); _mi(root, "StartLine", load(dir + "/start_line.res"))
	# radar trap on the longest straight
	var ri := n / 3
	if c.has("radar_at"):
		for i in n:
			if Vector2(center[i].x - c["radar_at"][0], center[i].z - c["radar_at"][1]).length() < Vector2(center[ri].x - c["radar_at"][0], center[ri].z - c["radar_at"][1]).length(): ri = i
	var radar := Area3D.new(); radar.name = "RadarTrap"; root.add_child(radar)
	radar.transform = Transform3D(_face(tang[ri]), center[ri] + Vector3.UP * 1.0)
	var rcs := CollisionShape3D.new(); var rbox := BoxShape3D.new(); rbox.size = Vector3(W + 2.0, 3.0, 2.0); rcs.shape = rbox; radar.add_child(rcs)

	# ---------------- scenery
	var deco := Node3D.new(); deco.name = "Scenery"; root.add_child(deco)
	var b_st := SurfaceTool.new(); b_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lit_st := SurfaceTool.new(); lit_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lamp_st := SurfaceTool.new(); lamp_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var head_st := SurfaceTool.new(); head_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mark_st := SurfaceTool.new(); mark_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tree_st := SurfaceTool.new(); tree_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if c["theme"] == "london":      # flat shading for the new city
		b_st.set_smooth_group(-1); tree_st.set_smooth_group(-1)
		_reserve_london()
	# centre / lane markings
	for i in range(0, n, 5):
		if (i / 5) % 2 == 1: continue
		var p: Vector3 = (edges[i][0] + edges[i][1]) * 0.5 + Vector3.UP * 0.03
		var lanes := [0.0] if c["theme"] != "speedway" else [-W / 6.0, W / 6.0]
		for off in lanes:
			var q: Vector3 = p + right[i] * off + Vector3.UP * (tan(bank[i]) * off + 0.005)
			_box(mark_st, Transform3D(_face(tang[i]), q), Vector3(0.18, 0.02, 4.0), Color(0.95, 0.95, 0.9))
	# lamps every 30 m alternating sides
	var side := 1.0
	for i in range(0, n, 15):
		var e: Vector3 = edges[i][1 if side > 0 else 0]
		var base: Vector3 = e + right[i] * side * 0.6
		base.y = maxf(base.y, 0.0)
		var b := Basis(Vector3.UP, atan2(-side * right[i].x, -side * right[i].z))
		var xf := Transform3D(b, base)
		_box(lamp_st, xf * Transform3D(Basis(), Vector3(0, 3.0, 0)), Vector3(0.18, 6.0, 0.18), Color(0.2, 0.2, 0.22))
		_box(lamp_st, xf * Transform3D(Basis(), Vector3(0, 6.0, -1.0)), Vector3(0.12, 0.12, 2.2), Color(0.2, 0.2, 0.22))
		_box(head_st, xf * Transform3D(Basis(), Vector3(0, 5.88, -1.95)), Vector3(0.38, 0.14, 0.7), Color(1.0, 0.9, 0.65))
		side = -side
	# buildings / stands along both sides, never closer than the walls + a sidewalk
	props = load("res://tools/track_generator/props_lib.gd").new(b_st, lit_st, name.hash())
	var spacing := 26.0 if c["theme"] in ["miami", "paris"] else 22.0
	var acc := 0.0
	for i in n:
		acc += 2.0
		if acc < spacing: continue
		acc = 0.0
		for sd in [-1.0, 1.0]:
			_place_building(c, center, right, i, sd, W, b_st, lit_st, tree_st)
	# themed landmarks
	if c["theme"] == "paris":
		_eiffel(b_st, Vector3(-420, 0, -900))
		var ap: Array = c["arch_at"]
		_arch(b_st, Vector3(ap[0], 0, ap[1]))
	if c["theme"] == "miami":
		_beach(b_st, center)
	if c["theme"] == "speedway":
		_speedway_extras(b_st, lit_st, center, right, tang, edges, W)
	if c["theme"] == "london":
		_london_landmarks(c, center, right, tang, W)
		b_st.generate_normals()
	_landmarks(c["theme"], center, W)
	var meshes := {"buildings": [b_st, _vmat()], "lit": [lit_st, _unshaded()], "lamps": [lamp_st, _vmat()], "lamp_heads": [head_st, _emit(Color(1.0, 0.9, 0.65), 1.6)],
		"marks": [mark_st, _vmat()], "trees": [tree_st, _vmat()]}
	for key in meshes:
		var st: SurfaceTool = meshes[key][0]
		var m := ArrayMesh.new(); st.commit(m)
		if m.get_surface_count() == 0: continue
		m.surface_set_material(0, meshes[key][1])
		_save(m, dir + "/" + key + ".res")
		var mi := _mi(deco, key.capitalize().replace(" ", ""), load(dir + "/" + key + ".res"))
		if key in ["marks", "lit", "lamp_heads"]: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# buildings, landmarks, trees and lamps are solid
		if key in ["buildings", "trees", "lamps"]:
			var shape := m.create_trimesh_shape()
			_save(shape, dir + "/" + key + "_shape.res")
			var body := StaticBody3D.new(); body.name = key.capitalize().replace(" ", "") + "Collision"
			deco.add_child(body)
			var csx := CollisionShape3D.new(); csx.name = "Shape"; csx.shape = load(dir + "/" + key + "_shape.res"); body.add_child(csx)

	# ---------------- environment + sun
	var themes = JSON.parse_string(FileAccess.get_file_as_string("res://tools/track_generator/glowup_themes.json"))
	var th: Dictionary = themes[name]
	var we := WorldEnvironment.new(); we.name = "WorldEnvironment"; root.add_child(we)
	we.environment = _env(th)
	var sun := DirectionalLight3D.new(); sun.name = "Sun"; root.add_child(sun)
	var e := deg_to_rad(float(th["sun_elev"])); var az := deg_to_rad(float(th["sun_az"]))
	var to_sun := Vector3(cos(e) * sin(az), sin(e), cos(e) * cos(az))
	sun.transform = Transform3D(Basis.looking_at(-to_sun, Vector3.UP), Vector3(0, 80, 0))
	sun.light_color = _c(th["sun_col"]); sun.light_energy = float(th["sun_e"])
	sun.shadow_enabled = true; sun.shadow_bias = 0.04; sun.shadow_blur = 1.5
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 140.0
	sun.set_script(load("res://Tracks/glowup/track_sun.gd"))

	_own(root, root)
	var ps := PackedScene.new()
	var err := ps.pack(root)
	ResourceSaver.save(ps, OUT + str(c["file"]) + ".tscn")
	print("BUILT ", name, " samples=", n, " length_m=", int(n * 2.0), " waypoints=", k - 1, " err=", err)
	quit()

# ---------------------------------------------------------------- layout helpers
## drop waypoints that sit almost on top of each other (your corner clusters) so the spline stays smooth
func _clean_route(pts: Array) -> Array:
	var out := []
	for p in pts:
		if out.is_empty() or Vector2(p[0] - out[-1][0], p[1] - out[-1][1]).length() > 9.0:
			out.append(p)
	if out.size() > 3 and Vector2(out[0][0] - out[-1][0], out[0][1] - out[-1][1]).length() < 9.0:
		out.pop_back()
	return out

## Ramer-Douglas-Peucker on a closed loop: corner clusters collapse into one corner
func _rdp_closed(pts: Array, eps: float) -> Array:
	var P := []
	for p in pts: P.append(Vector2(p[0], p[1]))
	# split the loop at the point farthest from the first one
	var far := 0; var fd := 0.0
	for i in P.size():
		var d: float = (P[i] as Vector2).distance_to(P[0])
		if d > fd: fd = d; far = i
	var a := _rdp(P.slice(0, far + 1), eps)
	var b := _rdp(P.slice(far) + [P[0]], eps)
	var out := a.slice(0, a.size() - 1) + b.slice(0, b.size() - 1)
	return out

func _rdp(P: Array, eps: float) -> Array:
	if P.size() < 3: return P
	var a: Vector2 = P[0]; var b: Vector2 = P[-1]
	var idx := 0; var dmax := 0.0
	for i in range(1, P.size() - 1):
		var d: float = _seg_d(P[i], a, b)
		if d > dmax: dmax = d; idx = i
	if dmax > eps:
		var l := _rdp(P.slice(0, idx + 1), eps)
		var r := _rdp(P.slice(idx), eps)
		return l.slice(0, l.size() - 1) + r
	return [a, b]

func _seg_d(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)

## straight segments joined by circular arcs; each arc's radius is limited so it fits
## between its neighbours, which makes loops and folded walls impossible
func _filleted(P: Array, W: float, want_r: float) -> Array:
	var n := P.size()
	var out := []
	var tin := []; var tout := []; var arcs := []
	for i in n:
		var a: Vector2 = P[(i - 1 + n) % n]; var b: Vector2 = P[i]; var c2: Vector2 = P[(i + 1) % n]
		var d1 := (b - a).normalized(); var d2 := (c2 - b).normalized()
		var th := absf(d1.angle_to(d2))
		var maxt := 0.48 * minf(a.distance_to(b), b.distance_to(c2))
		var r := want_r
		if th > 0.01:
			r = minf(want_r, maxt / tan(th * 0.5))
			r = maxf(r, minf(W * 1.4, maxt / tan(th * 0.5)))
		var tl := r * tan(th * 0.5) if th > 0.01 else 0.0
		tin.append(b - d1 * tl); tout.append(b + d2 * tl)
		arcs.append([b, d1, d2, r, th])
	for i in n:
		# arc around corner i
		var b: Vector2 = arcs[i][0]; var d1: Vector2 = arcs[i][1]; var d2: Vector2 = arcs[i][2]; var r: float = arcs[i][3]; var th: float = arcs[i][4]
		if th > 0.01:
			var turn := signf(d1.cross(d2))
			var nrm := Vector2(-d1.y, d1.x) * turn
			var ctr: Vector2 = tin[i] + nrm * r
			var a0: float = ((tin[i] as Vector2) - ctr).angle()
			var steps := maxi(int(r * th / 2.0), 2)
			for k in steps:
				var ang: float = a0 + turn * th * float(k) / steps
				out.append(ctr + Vector2(cos(ang), sin(ang)) * r)
		# straight to the next corner
		var s0: Vector2 = tout[i]; var s1: Vector2 = tin[(i + 1) % n]
		var L := s0.distance_to(s1)
		var cnt := maxi(int(L / 2.0), 1)
		for k in cnt:
			out.append(s0.lerp(s1, float(k) / cnt))
	var res := []
	for p in out: res.append(Vector3(p.x, 0, p.y))
	return res

## Round off corners tighter than the road can handle (otherwise the inside wall
## folds across the road). Only the tight spots move; the rest of the route stays put.
func _relax(c: Array, rmin: float) -> Array:
	var pts := c.duplicate()
	var n := pts.size()
	for it in 400:
		var moved := false
		var nxt := pts.duplicate()
		for i in n:
			var a: Vector3 = pts[(i - 4 + n) % n]; var b: Vector3 = pts[i]; var d: Vector3 = pts[(i + 4) % n]
			var ab := a.distance_to(b); var bd := b.distance_to(d); var ad := a.distance_to(d)
			var area2 := absf((b - a).cross(d - a).y)
			var rad := INF if area2 < 0.0001 else (ab * bd * ad) / (2.0 * area2)
			if rad < rmin:
				for k in range(-3, 4):
					var j := (i + k + n) % n
					var avg: Vector3 = (pts[(j - 1 + n) % n] + pts[(j + 1) % n]) * 0.5
					nxt[j] = (nxt[j] as Vector3).lerp(avg, 0.5)
				moved = true
		pts = nxt
		if not moved: break
	# even spacing again
	var out := [pts[0]]
	var acc := 0.0
	for i in range(1, n + 1):
		var a2: Vector3 = pts[i - 1]; var b2: Vector3 = pts[i % n]
		var dd := a2.distance_to(b2)
		acc += dd
		while acc >= 2.0:
			acc -= 2.0
			out.append(b2.lerp(a2, acc / maxf(dd, 0.0001)))
	return out

## rotate the loop so the start/finish sits in the middle of the longest straight
func _start_on_longest_straight(c: Array) -> Array:
	var n := c.size()
	var best_len := 0; var best_mid := 0
	var run := 0; var run_start := 0
	for i in range(1, n * 2):
		var a: Vector3 = c[(i - 1) % n]; var b: Vector3 = c[i % n]; var d: Vector3 = c[(i + 1) % n]
		var straight := absf((b - a).signed_angle_to(d - b, Vector3.UP)) < 0.01
		if straight:
			if run == 0: run_start = i
			run += 1
			if run > best_len and run < n:
				best_len = run; best_mid = (run_start + run / 2) % n
		else:
			run = 0
	return c.slice(best_mid) + c.slice(0, best_mid)

func _spline(pts: Array, step: float) -> Array:
	var P := []
	for p in pts: P.append(Vector3(p[0], 0, p[1]))
	var out := []
	var m := P.size()
	for i in m:
		var p0: Vector3 = P[(i - 1 + m) % m]; var p1: Vector3 = P[i]; var p2: Vector3 = P[(i + 1) % m]; var p3: Vector3 = P[(i + 2) % m]
		var seg := p1.distance_to(p2)
		var cnt := maxi(int(seg / step), 1)
		for k in cnt:
			var t := float(k) / cnt
			out.append(_cr(p0, p1, p2, p3, t))
	# resample to even spacing
	var res := [out[0]]
	var acc := 0.0
	for i in range(1, out.size() + 1):
		var a: Vector3 = out[i - 1]; var b: Vector3 = out[i % out.size()]
		var d := a.distance_to(b)
		acc += d
		while acc >= step:
			acc -= step
			res.append(b.lerp(a, acc / maxf(d, 0.0001)))
	return res

func _cr(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2 := t * t; var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)

func _oval_centerline() -> Array:
	# tri-oval: two 360 m straights, 140 m radius turns, front stretch bowed out by 45 m
	var pts := []
	var Ls := 360.0; var R := 140.0
	var step := 2.0
	var s := 0.0
	var per := 2.0 * Ls + 2.0 * PI * R
	while s < per:
		var p: Vector3
		if s < Ls:                                  # front stretch (x = +R), heading -z, with the tri-oval bow
			var t := s / Ls
			p = Vector3(R + 25.0 * pow(sin(PI * t), 2.0), 0, Ls * 0.5 - s)   # smooth bow, no kinks
		elif s < Ls + PI * R:                       # turn 1-2
			var a := (s - Ls) / R
			p = Vector3(R * cos(a), 0, -Ls * 0.5 - R * sin(a))
		elif s < 2.0 * Ls + PI * R:                 # back stretch, heading +z
			var t2 := s - Ls - PI * R
			p = Vector3(-R, 0, -Ls * 0.5 + t2)
		else:                                       # turn 3-4
			var a2 := (s - 2.0 * Ls - PI * R) / R
			p = Vector3(-R * cos(a2), 0, Ls * 0.5 + R * sin(a2))
		pts.append(p)
		s += step
	# start/finish in the middle of the front stretch (the tri-oval apex), like real ovals
	var k0 := int((Ls * 0.5) / step)
	return pts.slice(k0) + pts.slice(0, k0)

# ---------------------------------------------------------------- geometry helpers
func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c2: Vector3, d: Vector3, col: Color):
	# Godot treats clockwise triangles as front faces
	for v in [a, c2, b, a, d, c2]:
		st.set_color(col); st.add_vertex(v)

func _box(st: SurfaceTool, xf: Transform3D, size: Vector3, col := Color.WHITE):
	var bm := BoxMesh.new(); bm.size = size
	var arr := bm.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]; var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for k in idx:
		st.set_color(col); st.set_normal((xf.basis * nn[k]).normalized()); st.add_vertex(xf * v[k])

func _face(t: Vector3) -> Basis:
	return Basis.looking_at(t, Vector3.UP)

func _mi(parent: Node, nm: String, mesh: Mesh) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.name = nm; mi.mesh = mesh; parent.add_child(mi); return mi

func _own(n: Node, root: Node):
	for ch in n.get_children():
		ch.owner = root
		_own(ch, root)

func _save(r: Resource, p: String):
	ResourceSaver.save(r, p, ResourceSaver.FLAG_COMPRESS)

func _c(a: Array) -> Color: return Color(a[0], a[1], a[2])
func _mat(col: Color, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = col; m.roughness = rough; return m
func _vmat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 0.85; return m
func _unshaded() -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; return m
func _emit(col: Color, e: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = col; m.emission_enabled = true; m.emission = col; m.emission_energy_multiplier = e; return m

func _env(th: Dictionary) -> Environment:
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = _c(th["sky_top"]); sm.sky_horizon_color = _c(th["sky_hor"])
	sm.ground_bottom_color = _c(th["gnd_bot"]); sm.ground_horizon_color = _c(th["gnd_hor"])
	sm.sky_curve = 0.12; sm.sun_angle_max = 20.0; sm.sun_curve = 0.08
	var sky := Sky.new(); sky.sky_material = sm
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY; e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_energy = float(th["amb_e"])
	if th.has("amb_col"):
		e.ambient_light_color = _c(th["amb_col"]); e.ambient_light_sky_contribution = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.tonemap_exposure = float(th.get("exp", 1.0))
	e.glow_enabled = true; e.glow_intensity = 0.9 if th["night"] else 0.55; e.glow_bloom = 0.0
	e.glow_hdr_threshold = 0.85 if th["night"] else 1.1
	e.fog_enabled = true; e.fog_light_color = _c(th["fog_col"]); e.fog_density = float(th["fog"]); e.fog_sky_affect = 0.25
	e.adjustment_enabled = true; e.adjustment_contrast = 1.06; e.adjustment_saturation = 1.12
	return e

func _min_road_dist(center: Array, p: Vector3) -> float:
	var best := INF
	for i in range(0, center.size(), 3):
		var q: Vector3 = center[i]
		best = minf(best, Vector2(p.x - q.x, p.z - q.z).length())
	return best

func _place_building(c: Dictionary, center: Array, right: Array, i: int, sd: float, W: float, st: SurfaceTool, lit: SurfaceTool, trees: SurfaceTool):
	var theme: String = c["theme"]
	if theme in ["abudhabi", "airport", "chernobyl", "vegas", "newyork", "split", "london"]:
		_place_themed(theme, center, right, i, sd, W)
		return
	var r: Vector3 = right[i]
	var p: Vector3 = center[i]
	if theme == "speedway":
		return
	var depth := rng.randf_range(14.0, 26.0)
	var width := rng.randf_range(16.0, 24.0)
	var setback := W * 0.5 + 1.0 + 6.0          # wall + sidewalk
	var pos: Vector3 = p + r * sd * (setback + depth * 0.5)
	# keep every corner of the footprint clear of ANY part of the track (corners, other straights)
	var ang0 := atan2(r.x * sd, r.z * sd)
	var bb := Basis(Vector3.UP, ang0)
	for cx in [-0.5, 0.5]:
		for cz in [-0.5, 0.5]:
			var corner: Vector3 = pos + bb * Vector3(cx * width, 0, cz * depth)
			if _min_road_dist(center, corner) < W * 0.5 + 3.0:
				return
	var ang := atan2(r.x * sd, r.z * sd)
	var b := Basis(Vector3.UP, ang)
	var h: float
	var col: Color
	if theme == "miami":
		h = rng.randf_range(10.0, 26.0)
		var pastel := [Color(0.98, 0.72, 0.78), Color(0.62, 0.90, 0.84), Color(0.98, 0.92, 0.62), Color(0.72, 0.82, 0.98), Color(0.86, 0.76, 0.96), Color(0.98, 0.97, 0.93)]
		col = pastel[rng.randi() % pastel.size()]
	else:
		h = rng.randf_range(18.0, 24.0)
		col = [Color(0.90, 0.86, 0.76), Color(0.88, 0.83, 0.72), Color(0.92, 0.89, 0.81)][rng.randi() % 3]
	_box(st, Transform3D(b, pos + Vector3(0, h * 0.5, 0)), Vector3(width, h, depth), col)
	var face: Vector3 = -r * sd
	var fc := pos + face * (depth * 0.5 + 0.12)
	var tr := face.cross(Vector3.UP).normalized()
	if theme == "paris":
		# zinc mansard roof + dormers, balcony line, rows of tall windows
		_box(st, Transform3D(b, pos + Vector3(0, h + 2.2, 0)), Vector3(width * 0.96, 4.4, depth * 0.86), Color(0.36, 0.40, 0.46))
		_box(st, Transform3D(Basis.looking_at(face, Vector3.UP), fc + Vector3(0, h * 0.62, 0) + face * 0.3), Vector3(width, 0.25, 0.6), Color(0.12, 0.12, 0.13))
	if theme == "miami":
		# neon trim along the roofline and a stripe down the middle (art deco)
		var neon: Color = [Color(1, 0.3, 0.7), Color(0.2, 0.95, 1.0), Color(0.6, 0.4, 1.0)][rng.randi() % 3]
		_box(lit, Transform3D(Basis.looking_at(face, Vector3.UP), fc + Vector3(0, h - 0.6, 0)), Vector3(width, 0.35, 0.2), neon)
		_box(st, Transform3D(b, pos + Vector3(0, h + 1.5, 0)), Vector3(width * 0.3, 3.0, depth * 0.3), col.darkened(0.1))
	var floors := int(h / 3.6)
	var cols := int(width / 3.2)
	for fl in range(1, floors):
		for cx in cols:
			var on := rng.randf() < (0.25 if theme == "miami" else 0.12)
			var wc := Color(1.0, 0.86, 0.58) if on else Color(0.12, 0.15, 0.20)
			var wp := fc + tr * ((cx - (cols - 1) * 0.5) * 3.2) + Vector3.UP * (fl * 3.6)
			_box(lit if on else st, Transform3D(Basis.looking_at(face, Vector3.UP), wp), Vector3(1.4, 2.0, 0.2), wc)
	# street trees between building and wall
	var tp: Vector3 = p + r * sd * (W * 0.5 + 4.0)
	if _min_road_dist(center, tp) > W * 0.5 + 2.5:
		if theme == "miami": _palm(trees, tp)
		else: _plane_tree(trees, tp)

func _place_themed(theme: String, center: Array, right: Array, i: int, sd: float, W: float):
	var r: Vector3 = right[i]; var p: Vector3 = center[i]
	var out: Vector3 = r * sd
	var face := Basis.looking_at(-out, Vector3.UP)
	# small roadside item behind the wall
	var tp: Vector3 = p + out * (W * 0.5 + 3.0)
	if _min_road_dist(center, tp) > W * 0.5 + 2.2 and not (theme == "london" and _in_river(tp, 2.0)):
		match theme:
			"abudhabi", "vegas": props._palm(tp, rng.randf_range(7.0, 10.0))
			"split": (props._palm(tp, rng.randf_range(6.0, 8.0)) if rng.randf() < 0.5 else props._cypress(tp))
			"newyork": (props._street_tree(tp) if rng.randf() < 0.7 else props._hydrant(tp))
			"chernobyl": props._dead_tree(tp)
			"airport": props._runway_light(tp)
			"london": props._london_tree(tp + r.cross(Vector3.UP) * 9.0 * (1.0 if _min_road_dist(center, tp + r.cross(Vector3.UP) * 9.0) > W * 0.5 + 2.2 and not _in_river(tp + r.cross(Vector3.UP) * 9.0, 2.0) else 0.0))
	if theme == "london" and _in_river(p + out * (W * 0.5 + 14.0), 24.0): return      # keep the river view open
	# the building
	var bw := rng.randf_range(16.0, 24.0); var bd := rng.randf_range(12.0, 18.0)
	if theme == "airport": bw *= 1.4; bd *= 1.4
	if theme == "chernobyl": bw *= 1.4
	var bp: Vector3 = p + out * (W * 0.5 + 7.0 + bd * 0.5)
	for cx in [-0.5, 0.5]:
		for cz in [-0.5, 0.5]:
			if _min_road_dist(center, bp + face * Vector3(cx * bw, 0, cz * bd)) < W * 0.5 + 4.0:
				return
			if theme == "london" and _in_river(bp + face * Vector3(cx * bw, 0, cz * bd), 2.0):
				return
	for o in _placed:
		if Vector2(bp.x - o[0], bp.z - o[1]).length() < o[2] + maxf(bw, bd) * 0.55:
			return
	_placed.append([bp.x, bp.z, maxf(bw, bd) * 0.55])
	match theme:
		"abudhabi": props._apartment(bp, face, bw, bd, rng.randf_range(14.0, 30.0))
		"vegas": props._casino(bp, face, bw, bd, rng.randf_range(16.0, 34.0))
		"newyork":
			if rng.randf() < 0.35: props._apartment(bp, face, bw, bd, rng.randf_range(40.0, 90.0))   # mid-rise towers between brownstones
			else: props._brownstones(bp, face, bw, bd)
		"london":
			if rng.randf() < 0.3: props._office(bp, face, bw, bd, rng.randf_range(18.0, 34.0))
			else: props._terrace(bp, face, bw, bd)
		"split": props._med_house(bp, face, bw * 0.8, bd * 0.8)
		"chernobyl": props._panel_block(bp, face, bw / 1.4, bd, rng.randf_range(15.0, 27.0))
		"airport": (props._hangar(bp, face, bw, bd) if rng.randf() < 0.6 else props._terminal(bp, face, bw / 1.4, bd))

var _placed := []

func _landmarks(theme: String, center: Array, W: float) -> void:
	var wanted := {"abudhabi": ["mosque", "mosque", "mosque", "mosque"], "chernobyl": ["ferris", "reactor"], "airport": ["tower", "plane", "plane", "plane", "plane"],
		"split": ["bell", "bell"], "vegas": ["pylon", "pylon", "pylon", "pylon", "pylon", "pylon"], "newyork": ["watertower", "watertower"]}
	for kind in wanted.get(theme, []):
		var rad: float = {"mosque": 24.0, "ferris": 20.0, "reactor": 40.0, "tower": 8.0, "plane": 22.0, "bell": 5.0, "pylon": 4.0, "watertower": 3.0}[kind]
		for attempt in 400:
			var i := rng.randi() % center.size()
			var a: Vector3 = center[i]; var b: Vector3 = center[(i + 1) % center.size()]
			var d := (b - a).normalized(); var r := d.cross(Vector3.UP)
			var side := -1.0 if rng.randf() < 0.5 else 1.0
			var pos: Vector3 = a + r * side * rng.randf_range(W * 0.5 + rad + 10.0, W * 0.5 + rad + 70.0)
			if _min_road_dist(center, pos) < W * 0.5 + rad + 6.0: continue
			var clash := false
			for o in _placed:
				if Vector2(pos.x - o[0], pos.z - o[1]).length() < o[2] + rad + 2.0: clash = true; break
			if clash: continue
			_placed.append([pos.x, pos.z, rad])
			var face := Basis.looking_at(-r * side, Vector3.UP)
			match kind:
				"mosque": props._mosque(pos, face, rng.randf_range(0.9, 1.2))
				"ferris": props._ferris(pos, face)
				"reactor": _reactor(pos, face)
				"tower": props._control_tower(pos)
				"plane": props._plane(pos, Basis(Vector3.UP, rng.randf() * TAU))
				"bell": props._bell_tower(pos)
				"pylon": props._pylon_sign(pos, face)
				"watertower": props._water_tower(pos)
			break

func _reactor(p: Vector3, face: Basis):
	var xf := Transform3D(face, p)
	var grey := Color(0.60, 0.60, 0.56)
	props._box(props.st, xf * Transform3D(Basis(), Vector3(0, 14, 0)), Vector3(70, 28, 40), grey)
	props._box(props.st, xf * Transform3D(Basis(), Vector3(20, 34, 0)), Vector3(22, 12, 22), grey.darkened(0.1))
	props._prism(props.st, xf * Vector3(-20, 28, 0), 4.5, 3.6, 46, 10, Color(0.70, 0.68, 0.64))
	for k in 4:
		props._prism(props.st, xf * Vector3(-20, 34 + k * 9.0, 0), 4.4 - k * 0.2, 4.4 - k * 0.2, 1.5, 10, Color(0.70, 0.24, 0.20) if k % 2 == 0 else Color(0.9, 0.9, 0.9))

# ---------------------------------------------------------------- London
const RIVER_HALF := 50.0
const WATER_Y := -3.0
var _river := PackedVector2Array()

func _in_river(p: Vector3, margin := 0.0) -> bool:
	var q := Vector2(p.x, p.z)
	for i in range(1, _river.size()):
		if Geometry2D.get_closest_point_to_segment(q, _river[i - 1], _river[i]).distance_to(q) < RIVER_HALF + margin:
			return true
	return false

## smooth centre line of the river through the given points
func _make_river(pts: Array):
	var c := Curve2D.new()
	for i in pts.size():
		var a: Array = pts[maxi(i - 1, 0)]; var b: Array = pts[mini(i + 1, pts.size() - 1)]
		var near := minf(Vector2(pts[i][0] - a[0], pts[i][1] - a[1]).length(), Vector2(b[0] - pts[i][0], b[1] - pts[i][1]).length())
		var t := Vector2(b[0] - a[0], b[1] - a[1]).normalized() * near * 0.33
		c.add_point(Vector2(pts[i][0], pts[i][1]), -t, t)
	c.bake_interval = 12.0
	_river = c.get_baked_points()

## ground with the river cut out of it, bank walls and the water
func _river_ground(gb: Node3D, dir: String, gcol: Color):
	var left := PackedVector2Array(); var right_b := PackedVector2Array()
	for i in _river.size():
		var t := (_river[mini(i + 1, _river.size() - 1)] - _river[maxi(i - 1, 0)]).normalized()
		var r := Vector2(-t.y, t.x)                  # right-hand bank, looking downstream
		left.append(_river[i] - r * RIVER_HALF); right_b.append(_river[i] + r * RIVER_HALF)
	var g := SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES)
	var north := left.duplicate(); north.append_array([Vector2(2500, -2500), Vector2(-2500, -2500), Vector2(-2500, 2500)])
	var south := right_b.duplicate(); south.append(Vector2(2500, 2500))
	for poly in [north, south]:
		var tri := Geometry2D.triangulate_polygon(poly)
		if tri.is_empty(): push_error("river ground did not triangulate")
		for k in range(0, tri.size(), 3):
			var a: Vector2 = poly[tri[k]]; var b: Vector2 = poly[tri[k + 1]]; var d: Vector2 = poly[tri[k + 2]]
			if (b - a).cross(d - a) < 0.0:
				var swap := b; b = d; d = swap
			for v in [a, b, d]:
				g.set_color(gcol); g.set_normal(Vector3.UP); g.add_vertex(Vector3(v.x, -0.06, v.y))
	var gm := ArrayMesh.new(); g.commit(gm); gm.surface_set_material(0, _mat(gcol, 0.95))
	_save(gm, dir + "/ground.res"); _mi(gb, "GroundMesh", load(dir + "/ground.res"))
	# stone banks with a low parapet, open where a bridge lands
	var bk := SurfaceTool.new(); bk.begin(Mesh.PRIMITIVE_TRIANGLES); bk.set_smooth_group(-1)
	for bank in [left, right_b]:
		for i in range(1, bank.size()):
			var p0 := Vector3(bank[i - 1].x, 0, bank[i - 1].y); var p1 := Vector3(bank[i].x, 0, bank[i].y)
			if p0.length() > 1400.0: continue
			var mid := (p0 + p1) * 0.5
			var b := Basis.looking_at((p1 - p0).normalized(), Vector3.UP)
			_box(bk, Transform3D(b, mid + Vector3(0, -2.05, 0)), Vector3(1.2, 4.0, p0.distance_to(p1) + 0.6), Color(0.50, 0.48, 0.43))
			if _min_road_dist(_road_line, mid) > 17.0:
				_box(bk, Transform3D(b, mid + Vector3(0, 0.45, 0)), Vector3(0.6, 1.0, p0.distance_to(p1) + 0.3), Color(0.66, 0.64, 0.58))
	var bm := ArrayMesh.new(); bk.commit(bm); bm.surface_set_material(0, _vmat())
	_save(bm, dir + "/banks.res"); _mi(gb, "Banks", load(dir + "/banks.res"))
	var wm := PlaneMesh.new(); wm.size = Vector2(5000, 5000)
	var water := _mat(Color(0.20, 0.27, 0.28), 0.22); water.metallic_specular = 0.6
	wm.material = water
	var wmi := MeshInstance3D.new(); wmi.name = "Water"; wmi.mesh = wm; wmi.position.y = WATER_Y; gb.add_child(wmi)

var _road_line := []

## where the landmarks stand, so the ordinary buildings leave room for them
func _reserve_london():
	for r in [[-540, 577, 12], [-545, 620, 26], [-545, 670, 26], [-545, 715, 26], [-352, 372, 34], [270, -315, 72], [270, -250, 45], [-20, -205, 48], [-78, -205, 32], [45, -380, 34]]:
		_placed.append(r)

func _london_landmarks(c: Dictionary, center: Array, right: Array, tang: Array, W: float):
	props._clock_tower(Vector3(-540, 0, 577))
	props._palace(Vector3(-545, 0, 650), 120.0)
	props._wheel(Vector3(-388, 0, 372), Basis(Vector3.UP, -PI * 0.5), 44.0)
	props._cathedral(Vector3(270, 0, -292), Basis())
	props._column(Vector3(-12, 0, -205))
	props._office(Vector3(-78, 0, -205), Basis(Vector3.UP, -PI * 0.5), 62.0, 20.0, 19.0)
	props._circus_screens(Vector3(45, 0, -380), Basis(Vector3.UP, PI + 0.1))
	# bridge decks and piers under the road wherever it crosses the water
	var n := center.size()
	var run := 0
	for i in n:
		if not _in_river(center[i], 1.5):
			run = 0; continue
		run += 1
		var xf := Transform3D(_face(tang[i]), center[i])
		props._box(props.st, xf * Transform3D(Basis(), Vector3(0, -0.72, 0)), Vector3(W + 8.0, 1.3, 2.3), Color(0.40, 0.46, 0.42))
		for sx in [-1.0, 1.0]:
			props._box(props.st, xf * Transform3D(Basis(), Vector3(sx * (W * 0.5 + 3.9), 0.5, 0)), Vector3(0.4, 1.2, 2.3), Color(0.34, 0.50, 0.42))
		if run % 11 == 6 and center[i].x < 0.0:
			props._box(props.st, xf * Transform3D(Basis(), Vector3(0, -2.6, 0)), Vector3(W + 10.0, 3.0, 4.0), Color(0.56, 0.54, 0.48))
	var tb: Array = c["tower_bridge"]
	props._tower_bridge(Transform3D(Basis(), Vector3(tb[0], 0, tb[1])), W, 44.0)
	# buses and taxis waiting behind the wall, phone boxes on the pavement
	for i in range(12, n, 46):
		var sd := 1.0 if (i / 46) % 2 == 0 else -1.0
		var out: Vector3 = right[i] * sd
		var p: Vector3 = center[i] + out * (W * 0.5 + 3.2)
		if _in_river(p, 4.0) or not _clear_run(center, tang, i, p, W): continue
		if (i / 46) % 3 == 2: props._taxi(p, _face(tang[i]))
		else: props._bus(p, _face(tang[i]))
		var q: Vector3 = p + tang[i] * 8.0
		if _min_road_dist(center, q) > W * 0.5 + 2.4 and not _in_river(q, 3.0): props._phone_box(q, _face(-out))
	# a second row of plain buildings, so gaps between the terraces show more city
	for i in range(0, n, 13):
		for sd in [-1.0, 1.0]:
			var out: Vector3 = right[i] * sd
			var size := Vector3(rng.randf_range(20, 34), rng.randf_range(13, 27), rng.randf_range(16, 26))
			var p: Vector3 = center[i] + out * (W * 0.5 + rng.randf_range(48.0, 78.0))
			if _min_road_dist(center, p) < W * 0.5 + 34.0 or _in_river(p, 48.0): continue
			var clash := false
			for o in _placed:
				if Vector2(p.x - o[0], p.z - o[1]).length() < o[2] + 17.0: clash = true; break
			if clash: continue
			_placed.append([p.x, p.z, 17.0])
			var xf := Transform3D(Basis.looking_at(-out, Vector3.UP), p)
			var col: Color = [Color(0.42, 0.32, 0.25), Color(0.50, 0.48, 0.44), Color(0.36, 0.25, 0.21), Color(0.40, 0.44, 0.48)][rng.randi() % 4]
			props._box(props.st, xf * Transform3D(Basis(), Vector3(0, size.y * 0.5, 0)), size, col)
			props._box(props.st, xf * Transform3D(Basis(), Vector3(0, size.y + 1.0, 0)), Vector3(size.x - 2.0, 2.0, size.z - 3.0), Color(0.24, 0.26, 0.30))
	# city behind the streets
	for t in [[640, -330, 0, 120], [720, -210, 2, 105], [610, -470, 2, 130], [760, -400, 2, 90], [450, 330, 1, 190], [560, 250, 2, 70],
			[330, 300, 2, 60], [-90, 300, 2, 55], [80, 330, 2, 75], [-740, 380, 2, 50], [-720, 180, 2, 45], [-420, -260, 2, 40]]:
		var tp := Vector3(t[0], 0, t[1])
		if _min_road_dist(center, tp) < 40.0 or _in_river(tp, 20.0): push_error("tower in the way: %s" % [t])
		props._city_skyline(tp, t[2], t[3])

func _clear_run(center: Array, tang: Array, i: int, p: Vector3, W: float) -> bool:
	for d in [-5.5, 0.0, 5.5]:
		if _min_road_dist(center, p + tang[i] * d) < W * 0.5 + 2.4: return false
	return true

func _palm(st: SurfaceTool, p: Vector3):
	var h := rng.randf_range(7.0, 10.0)
	_box(st, Transform3D(Basis(), p + Vector3(0, h * 0.5, 0)), Vector3(0.45, h, 0.45), Color(0.55, 0.42, 0.28))
	for k in 5:
		var a := TAU * k / 5.0
		var b := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.35)
		_box(st, Transform3D(b, p + Vector3(0, h, 0) + Vector3(sin(a), -0.3, cos(a)) * 1.6), Vector3(0.9, 0.12, 3.4), Color(0.22, 0.58, 0.26))

func _plane_tree(st: SurfaceTool, p: Vector3):
	_box(st, Transform3D(Basis(), p + Vector3(0, 2.0, 0)), Vector3(0.4, 4.0, 0.4), Color(0.45, 0.38, 0.30))
	_box(st, Transform3D(Basis(Vector3.UP, rng.randf() * PI), p + Vector3(0, 5.5, 0)), Vector3(4.2, 3.4, 4.2), Color(0.30, 0.48, 0.22))
	_box(st, Transform3D(Basis(Vector3.UP, rng.randf() * PI), p + Vector3(0, 6.8, 0)), Vector3(3.0, 2.0, 3.0), Color(0.34, 0.52, 0.25))

func _eiffel(st: SurfaceTool, base: Vector3):
	# low-poly iron lattice tower, seen from across the city
	var col := Color(0.42, 0.34, 0.26)
	for k in 4:
		var a := PI * 0.25 + PI * 0.5 * k
		var foot := base + Vector3(cos(a), 0, sin(a)) * 62.0
		var mid := base + Vector3(cos(a), 0, sin(a)) * 22.0 + Vector3.UP * 115.0
		var seg := mid - foot
		var b := Basis.looking_at(seg.normalized(), Vector3.UP if absf(seg.normalized().y) < 0.99 else Vector3.FORWARD)
		_box(st, Transform3D(b, (foot + mid) * 0.5), Vector3(9.0, 9.0, seg.length()), col)
	_box(st, Transform3D(Basis(), base + Vector3(0, 57, 0)), Vector3(80, 5, 80), col)
	_box(st, Transform3D(Basis(), base + Vector3(0, 116, 0)), Vector3(48, 4, 48), col)
	_box(st, Transform3D(Basis(), base + Vector3(0, 190, 0)), Vector3(16, 150, 16), col)
	_box(st, Transform3D(Basis(), base + Vector3(0, 276, 0)), Vector3(10, 22, 10), col)
	_box(st, Transform3D(Basis(), base + Vector3(0, 300, 0)), Vector3(2, 26, 2), col)

func _arch(st: SurfaceTool, p: Vector3):
	var col := Color(0.90, 0.86, 0.76)
	_box(st, Transform3D(Basis(), p + Vector3(-15, 16, 0)), Vector3(12, 32, 22), col)
	_box(st, Transform3D(Basis(), p + Vector3(15, 16, 0)), Vector3(12, 32, 22), col)
	_box(st, Transform3D(Basis(), p + Vector3(0, 38, 0)), Vector3(42, 14, 22), col)
	_box(st, Transform3D(Basis(), p + Vector3(0, 46, 0)), Vector3(44, 2, 23), col.darkened(0.1))
	_box(st, Transform3D(Basis(), p + Vector3(0, 0.1, 0)), Vector3(60, 0.2, 60), Color(0.32, 0.50, 0.26))

func _beach(st: SurfaceTool, center: Array):
	# sand strip and ocean to the west of Ocean Drive (x < -20)
	_box(st, Transform3D(Basis(), Vector3(-75, -0.02, -180)), Vector3(110, 0.04, 1400), Color(0.93, 0.85, 0.66))
	_box(st, Transform3D(Basis(), Vector3(-640, -0.04, -180)), Vector3(1020, 0.04, 3000), Color(0.10, 0.52, 0.66))
	for k in 14:
		var p := Vector3(-60 + rng.randf_range(-15, 15), 0, -600 + k * 70.0)
		_palm(st, p)
		# lifeguard hut every other
		if k % 3 == 0:
			_box(st, Transform3D(Basis(), p + Vector3(-30, 2.0, 10)), Vector3(4, 3, 4), [Color(1.0, 0.55, 0.65), Color(0.5, 0.85, 0.95), Color(1.0, 0.85, 0.35)][k % 3])
			_box(st, Transform3D(Basis(), p + Vector3(-30, 0.5, 10)), Vector3(0.5, 1.0, 0.5), Color(0.6, 0.5, 0.4))

func _speedway_extras(st: SurfaceTool, lit: SurfaceTool, center: Array, right: Array, tang: Array, edges: Array, W: float):
	var n := center.size()
	# grandstands along the front stretch (outside = +right)
	for i in range(10, 170, 1):
		if i % 6 != 0: continue
		var r: Vector3 = right[i]; var t: Vector3 = tang[i]
		var base: Vector3 = edges[i][1] + r * 6.0
		var b := Basis.looking_at(-r, Vector3.UP)
		for tier in 10:
			var seat: Color = [Color(0.80, 0.12, 0.12), Color(0.12, 0.25, 0.65), Color(0.85, 0.85, 0.85)][(i / 6 + tier) % 3]
			_box(st, Transform3D(b, base + r * (tier * 2.2) + Vector3.UP * (tier * 1.6 + 0.8)), Vector3(12.6, 1.6, 2.2), seat)
		_box(st, Transform3D(b, base + r * 24.0 + Vector3.UP * 12.0), Vector3(12.6, 24.0, 3.0), Color(0.55, 0.56, 0.58))
		_box(st, Transform3D(b, base + r * 12.0 + Vector3.UP * 24.0), Vector3(12.6, 0.6, 26.0), Color(0.75, 0.76, 0.78))
	# catch fence posts on the outside wall
	for i in range(0, n, 4):
		var e: Vector3 = edges[i][1] + right[i] * 0.6
		_box(st, Transform3D(Basis(), e + Vector3.UP * 3.0), Vector3(0.15, 6.0, 0.15), Color(0.45, 0.46, 0.48))
	# sponsor boards on the inside wall
	for i in range(0, n, 20):
		var e2: Vector3 = edges[i][0] - right[i] * 1.2
		var colb: Color = [Color(1.0, 0.8, 0.1), Color(0.1, 0.5, 0.9), Color(0.9, 0.15, 0.15), Color(0.2, 0.7, 0.3)][(i / 20) % 4]
		_box(st, Transform3D(Basis.looking_at(tang[i], Vector3.UP), e2 + Vector3.UP * 1.6), Vector3(0.3, 1.2, 14.0), colb)
	# scoring pylon in the infield, light towers around
	_box(st, Transform3D(Basis(), Vector3(40, 22, 0)), Vector3(6, 44, 6), Color(0.15, 0.15, 0.18))
	for k in 12:
		_box(lit, Transform3D(Basis(), Vector3(40, 40 - k * 3.0, 3.05)), Vector3(4.5, 2.0, 0.1), Color(1.0, 0.85, 0.2) if k % 2 == 0 else Color(0.9, 0.9, 0.95))
	for k in 10:
		var a := TAU * k / 10.0
		var p := Vector3(cos(a) * 330.0, 0, sin(a) * 420.0)
		_box(st, Transform3D(Basis(), p + Vector3(0, 22, 0)), Vector3(1.2, 44, 1.2), Color(0.5, 0.5, 0.52))
		_box(lit, Transform3D(Basis(), p + Vector3(0, 45, 0)), Vector3(6, 3, 1), Color(1.0, 0.98, 0.9))
	# infield: pit road strip and garages
	_box(st, Transform3D(Basis(), Vector3(95, 0.02, 0)), Vector3(14, 0.04, 300), Color(0.32, 0.32, 0.34))
	for k in 12:
		_box(st, Transform3D(Basis(), Vector3(70, 3, -150 + k * 26.0)), Vector3(14, 6, 22), Color(0.85, 0.85, 0.88))
