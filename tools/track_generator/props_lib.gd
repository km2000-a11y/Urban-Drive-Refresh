extends RefCounted
## Themed low-poly props shared by the track builder.
## Everything goes into two SurfaceTools: st (shaded, vertex colours) and lit (unshaded glow).
var rng := RandomNumberGenerator.new()
var st: SurfaceTool
var lit: SurfaceTool

func _init(p_st: SurfaceTool, p_lit: SurfaceTool, seed_v: int):
	st = p_st; lit = p_lit; rng.seed = seed_v

# ---------------------------------------------------------------- primitives
func _box(s: SurfaceTool, xf: Transform3D, size: Vector3, col: Color):
	var bm := BoxMesh.new(); bm.size = size
	var arr := bm.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for k in idx:
		s.set_color(col); s.add_vertex(xf * v[k])

func _prism(s: SurfaceTool, base: Vector3, r0: float, r1: float, h: float, sides: int, col: Color):
	for k in sides:
		var a0 := TAU * k / sides; var a1 := TAU * (k + 1) / sides
		var p0 := base + Vector3(cos(a0) * r0, 0, sin(a0) * r0); var p1 := base + Vector3(cos(a1) * r0, 0, sin(a1) * r0)
		var q0 := base + Vector3(cos(a0) * r1, h, sin(a0) * r1); var q1 := base + Vector3(cos(a1) * r1, h, sin(a1) * r1)
		for v in [p0, q1, p1, p0, q0, q1]:
			s.set_color(col); s.add_vertex(v)
		var top := base + Vector3(0, h, 0)
		if r1 > 0.0:
			for v in [top, q1, q0]:
				s.set_color(col); s.add_vertex(v)

func _dome(s: SurfaceTool, base: Vector3, rad: float, col: Color, sides := 12, rings := 5):
	for j in rings:
		var a0 := PI * 0.5 * j / rings; var a1 := PI * 0.5 * (j + 1) / rings
		var r0 := cos(a0) * rad; var r1 := cos(a1) * rad
		var y0 := sin(a0) * rad; var y1 := sin(a1) * rad
		_prism(s, base + Vector3(0, y0, 0), r0, r1, y1 - y0, sides, col)

func _windows(s: SurfaceTool, xf: Transform3D, w: float, h: float, d: float, floors_from: float, lit_chance: float, dark: Color, glow: Color, spacing := 3.4):
	# window grid on the road-facing (-Z) side
	var floors := int((h - floors_from) / 3.3)
	var cols := int(w / spacing)
	for fl in floors:
		for cx in cols:
			var on := rng.randf() < lit_chance
			var p := Vector3((cx - (cols - 1) * 0.5) * spacing, floors_from + 1.6 + fl * 3.3, -d * 0.5 - 0.08)
			_box(lit if on else s, xf * Transform3D(Basis(), p), Vector3(1.5, 1.8, 0.16), glow if on else dark)

# ---------------------------------------------------------------- Abu Dhabi
func _palm(p: Vector3, h: float):
	var lean := Basis(Vector3.RIGHT, rng.randf_range(-0.08, 0.08))
	for k in 4:
		_box(st, Transform3D(lean, p + Vector3(0, h * (k + 0.5) / 4.0, 0)), Vector3(0.5 - k * 0.05, h / 4.0 + 0.05, 0.5 - k * 0.05), Color(0.56, 0.44, 0.30).darkened(k * 0.04))
	var top := p + lean * Vector3(0, h, 0)
	for k in 7:
		var a := TAU * k / 7.0 + rng.randf() * 0.3
		var b := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.45)
		_box(st, Transform3D(b, top + Vector3(sin(a), -0.5, cos(a)) * 1.7), Vector3(0.9, 0.1, 3.6), Color(0.20, 0.55, 0.24).lightened(rng.randf() * 0.1))

func _apartment(p: Vector3, face: Basis, w: float, d: float, h: float):
	var cols := [Color(0.93, 0.88, 0.78), Color(0.96, 0.94, 0.89), Color(0.86, 0.78, 0.64), Color(0.90, 0.84, 0.74)]
	var col: Color = cols[rng.randi() % cols.size()]
	var xf := Transform3D(face, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, d), col)
	_box(st, xf * Transform3D(Basis(), Vector3(0, h + 0.4, 0)), Vector3(w + 0.4, 0.8, d + 0.4), col.darkened(0.12))  # parapet
	_windows(st, xf, w, h, d, 0.0, 0.18, Color(0.20, 0.30, 0.36), Color(1.0, 0.86, 0.6))
	# balconies + AC units on the road-facing side
	var floors := int(h / 3.3)
	for fl in range(1, floors):
		if fl % 2 == 0:
			_box(st, xf * Transform3D(Basis(), Vector3(0, fl * 3.3, -d * 0.5 - 0.7)), Vector3(w * 0.8, 0.2, 1.4), col.darkened(0.08))
		if rng.randf() < 0.6:
			_box(st, xf * Transform3D(Basis(), Vector3(rng.randf_range(-w * 0.4, w * 0.4), fl * 3.3 + 0.6, -d * 0.5 - 0.35)), Vector3(0.9, 0.6, 0.5), Color(0.85, 0.85, 0.83))
	# rooftop water tanks
	for k in 2:
		_prism(st, (xf * Vector3(rng.randf_range(-w * 0.3, w * 0.3), h + 0.8, rng.randf_range(-d * 0.3, d * 0.3))), 0.9, 0.9, 1.4, 8, Color(0.92, 0.92, 0.92))

func _mosque(p: Vector3, face: Basis, sc: float):
	var white := Color(0.96, 0.95, 0.92); var gold := Color(0.86, 0.72, 0.36)
	var xf := Transform3D(face, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 5.0 * sc, 0)), Vector3(26 * sc, 10 * sc, 26 * sc), white)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 10.4 * sc, 0)), Vector3(27 * sc, 0.8 * sc, 27 * sc), white.darkened(0.06))
	_prism(st, xf * Vector3(0, 10.8 * sc, 0), 8.5 * sc, 8.5 * sc, 2.0 * sc, 16, white)
	_dome(st, xf * Vector3(0, 12.8 * sc, 0), 8.5 * sc, white, 16, 6)
	_prism(st, xf * Vector3(0, 21.3 * sc, 0), 0.25 * sc, 0.0, 2.5 * sc, 6, gold)
	for c in [Vector3(-10, 0, -10), Vector3(10, 0, -10), Vector3(-10, 0, 10), Vector3(10, 0, 10)]:
		_dome(st, xf * Vector3(c.x * sc, 10.8 * sc, c.z * sc), 3.0 * sc, white, 10, 4)
	# minarets
	for c in [Vector3(-17, 0, -17), Vector3(17, 0, -17)]:
		var b := xf * Vector3(c.x * sc, 0, c.z * sc)
		_prism(st, b, 1.6 * sc, 1.3 * sc, 30 * sc, 8, white)
		_prism(st, b + Vector3(0, 30 * sc, 0), 2.2 * sc, 2.2 * sc, 1.0 * sc, 8, white.darkened(0.06))
		_prism(st, b + Vector3(0, 31 * sc, 0), 1.1 * sc, 1.1 * sc, 5 * sc, 8, white)
		_prism(st, b + Vector3(0, 36 * sc, 0), 1.2 * sc, 0.0, 4 * sc, 8, gold)
	# arched entrance (dark) facing the road
	_box(st, xf * Transform3D(Basis(), Vector3(0, 3.5 * sc, -13.1 * sc)), Vector3(6 * sc, 7 * sc, 0.3), Color(0.30, 0.26, 0.22))

# ---------------------------------------------------------------- Las Vegas
func _casino(p: Vector3, face: Basis, w: float, d: float, h: float):
	var neon := [Color(1, 0.2, 0.7), Color(0.2, 0.9, 1.0), Color(1.0, 0.78, 0.15), Color(0.6, 0.3, 1.0), Color(0.3, 1.0, 0.4)]
	var col := [Color(0.85, 0.80, 0.72), Color(0.70, 0.60, 0.66), Color(0.30, 0.28, 0.36)][rng.randi() % 3] as Color
	var xf := Transform3D(face, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, d), col)
	_windows(st, xf, w, h, d, 6.0, 0.5, Color(0.12, 0.10, 0.16), Color(1.0, 0.9, 0.7))
	for k in 3:
		var nc: Color = neon[rng.randi() % neon.size()]
		_box(lit, xf * Transform3D(Basis(), Vector3(0, 1.0 + k * h * 0.33, -d * 0.5 - 0.2)), Vector3(w, 0.4, 0.2), nc)
	# big lit sign over the entrance + marquee
	_box(lit, xf * Transform3D(Basis(), Vector3(0, 7.5, -d * 0.5 - 0.6)), Vector3(w * 0.6, 3.0, 0.3), neon[rng.randi() % neon.size()])
	_box(st, xf * Transform3D(Basis(), Vector3(0, 4.0, -d * 0.5 - 2.0)), Vector3(w * 0.7, 0.4, 4.0), Color(0.9, 0.85, 0.75))
	_box(lit, xf * Transform3D(Basis(), Vector3(0, 3.7, -d * 0.5 - 4.0)), Vector3(w * 0.7, 0.3, 0.1), Color(1.0, 0.9, 0.5))

func _pylon_sign(p: Vector3, face: Basis):
	var xf := Transform3D(face, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 12, 0)), Vector3(1.2, 24, 1.2), Color(0.25, 0.25, 0.28))
	var nc := [Color(1, 0.2, 0.6), Color(0.2, 0.85, 1.0), Color(1.0, 0.8, 0.2)][rng.randi() % 3] as Color
	_box(lit, xf * Transform3D(Basis(), Vector3(0, 26, 0)), Vector3(9, 6, 1.2), nc)
	_box(lit, xf * Transform3D(Basis(), Vector3(0, 21.5, 0)), Vector3(7, 2.5, 1.0), Color(1, 1, 0.9))
	_box(st, xf * Transform3D(Basis(), Vector3(0, 29.4, 0)), Vector3(9.4, 0.6, 1.4), Color(0.2, 0.2, 0.22))

# ---------------------------------------------------------------- New York
func _brownstones(p: Vector3, face: Basis, w: float, d: float):
	var xf := Transform3D(face, p)
	var units := maxi(int(w / 6.0), 2)
	var uw := w / units
	for u in units:
		var col := [Color(0.48, 0.30, 0.24), Color(0.55, 0.36, 0.28), Color(0.62, 0.44, 0.34), Color(0.42, 0.28, 0.24)][rng.randi() % 4] as Color
		var h := rng.randf_range(12.0, 15.0)
		var x := (u - (units - 1) * 0.5) * uw
		var ux := xf * Transform3D(Basis(), Vector3(x, 0, 0))
		_box(st, ux * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(uw - 0.1, h, d), col)
		_box(st, ux * Transform3D(Basis(), Vector3(0, h + 0.4, -0.2)), Vector3(uw + 0.1, 0.8, d + 0.4), col.darkened(0.25))   # cornice
		_windows(st, ux, uw, h, d, 2.5, 0.35, Color(0.12, 0.13, 0.16), Color(1.0, 0.82, 0.55), 2.4)
		for k in 4:   # stoop stairs
			_box(st, ux * Transform3D(Basis(), Vector3(uw * 0.25, 0.25 + k * 0.4, -d * 0.5 - 2.2 + k * 0.5)), Vector3(1.6, 0.4, 0.5), Color(0.50, 0.42, 0.36))
	if rng.randf() < 0.5:
		_water_tower(xf * Vector3(rng.randf_range(-w * 0.3, w * 0.3), 15.0, 0))

func _water_tower(p: Vector3):
	for c in [Vector3(-1.2, 0, -1.2), Vector3(1.2, 0, -1.2), Vector3(-1.2, 0, 1.2), Vector3(1.2, 0, 1.2)]:
		_box(st, Transform3D(Basis(), p + c + Vector3(0, 1.5, 0)), Vector3(0.25, 3.0, 0.25), Color(0.25, 0.22, 0.20))
	_prism(st, p + Vector3(0, 3.0, 0), 2.0, 2.0, 3.6, 10, Color(0.50, 0.38, 0.28))
	_prism(st, p + Vector3(0, 6.6, 0), 2.1, 0.0, 1.6, 10, Color(0.30, 0.28, 0.26))

func _street_tree(p: Vector3):
	_box(st, Transform3D(Basis(), p + Vector3(0, 1.8, 0)), Vector3(0.35, 3.6, 0.35), Color(0.36, 0.28, 0.20))
	_box(st, Transform3D(Basis(Vector3.UP, rng.randf() * PI), p + Vector3(0, 4.8, 0)), Vector3(3.6, 3.0, 3.6), Color(0.26, 0.44, 0.20))
	_box(st, Transform3D(Basis(Vector3.UP, rng.randf() * PI), p + Vector3(0, 6.0, 0)), Vector3(2.4, 1.8, 2.4), Color(0.30, 0.50, 0.24))

func _hydrant(p: Vector3):
	_prism(st, p, 0.25, 0.22, 0.8, 8, Color(0.85, 0.15, 0.12))
	_box(st, Transform3D(Basis(), p + Vector3(0, 0.5, 0)), Vector3(0.7, 0.15, 0.15), Color(0.85, 0.15, 0.12))
	# a parked yellow cab next to it
	var b := Basis(Vector3.UP, rng.randf_range(-0.1, 0.1) + PI * 0.5)
	_box(st, Transform3D(b, p + Vector3(0, 0.75, 2.5)), Vector3(1.8, 0.9, 4.6), Color(0.98, 0.78, 0.10))
	_box(st, Transform3D(b, p + Vector3(0, 1.45, 2.5)), Vector3(1.6, 0.6, 2.4), Color(0.15, 0.17, 0.2))
	_box(lit, Transform3D(b, p + Vector3(0, 1.85, 2.5)), Vector3(0.8, 0.25, 0.35), Color(1, 0.95, 0.7))

# ---------------------------------------------------------------- Split
func _cypress(p: Vector3):
	_prism(st, p, 0.2, 0.2, 1.0, 6, Color(0.36, 0.28, 0.2))
	_prism(st, p + Vector3(0, 1.0, 0), 0.9, 0.0, 9.0, 7, Color(0.16, 0.30, 0.16))

func _med_house(p: Vector3, face: Basis, w: float, d: float):
	var xf := Transform3D(face, p)
	var col := [Color(0.96, 0.93, 0.86), Color(0.90, 0.86, 0.76), Color(0.94, 0.88, 0.74), Color(0.86, 0.82, 0.72)][rng.randi() % 4] as Color
	var h := rng.randf_range(7.0, 12.0)
	_box(st, xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, d), col)
	# terracotta hip roof
	var roof := Color(0.76, 0.36, 0.22)
	for k in 4:
		var t := k / 4.0
		_box(st, xf * Transform3D(Basis(), Vector3(0, h + 0.4 + t * 2.4, 0)), Vector3(w * (1.06 - t * 0.9), 0.62, d * (1.06 - t * 0.9)), roof.darkened(t * 0.1))
	# green shutters
	var floors := int(h / 3.2)
	var cols := int(w / 3.0)
	for fl in floors:
		for cx in cols:
			var px := (cx - (cols - 1) * 0.5) * 3.0
			_box(st, xf * Transform3D(Basis(), Vector3(px, 1.8 + fl * 3.2, -d * 0.5 - 0.08)), Vector3(1.3, 1.7, 0.15), Color(0.18, 0.42, 0.28))

func _bell_tower(p: Vector3):
	var stone := Color(0.88, 0.85, 0.76)
	_box(st, Transform3D(Basis(), p + Vector3(0, 14, 0)), Vector3(6, 28, 6), stone)
	_box(st, Transform3D(Basis(), p + Vector3(0, 25, -3.05)), Vector3(2, 4, 0.2), Color(0.2, 0.18, 0.16))
	_prism(st, p + Vector3(0, 28, 0), 4.2, 0.0, 9, 4, Color(0.74, 0.36, 0.22))

# ---------------------------------------------------------------- Chernobyl
func _panel_block(p: Vector3, face: Basis, w: float, d: float, h: float):
	var xf := Transform3D(face, p)
	var col := [Color(0.62, 0.62, 0.58), Color(0.55, 0.56, 0.54), Color(0.66, 0.64, 0.58)][rng.randi() % 3] as Color
	_box(st, xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w * 1.4, h, d), col)
	var floors := int(h / 2.9)
	var cols := int(w * 1.4 / 3.0)
	for fl in floors:
		_box(st, xf * Transform3D(Basis(), Vector3(0, fl * 2.9 + 0.05, -d * 0.5 - 0.06)), Vector3(w * 1.4, 0.12, 0.12), col.darkened(0.25))  # panel seams
		for cx in cols:
			var broken := rng.randf() < 0.35
			_box(st, xf * Transform3D(Basis(), Vector3((cx - (cols - 1) * 0.5) * 3.0, 1.4 + fl * 2.9, -d * 0.5 - 0.08)), Vector3(1.4, 1.4, 0.15),
				Color(0.05, 0.06, 0.06) if broken else Color(0.26, 0.30, 0.30))
	# rusty rooftop sign frame
	_box(st, xf * Transform3D(Basis(), Vector3(0, h + 2.0, 0)), Vector3(w * 0.8, 0.3, 0.3), Color(0.45, 0.24, 0.14))
	for k in 3:
		_box(st, xf * Transform3D(Basis(), Vector3((k - 1) * w * 0.35, h + 1.0, 0)), Vector3(0.2, 2.0, 0.2), Color(0.45, 0.24, 0.14))

func _dead_tree(p: Vector3):
	var bark := Color(0.30, 0.27, 0.24)
	var h := rng.randf_range(5.0, 8.0)
	_box(st, Transform3D(Basis(Vector3.FORWARD, rng.randf_range(-0.1, 0.1)), p + Vector3(0, h * 0.5, 0)), Vector3(0.35, h, 0.35), bark)
	for k in 4:
		var a := TAU * k / 4.0 + rng.randf()
		var b := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.8)
		_box(st, Transform3D(b, p + Vector3(sin(a) * 0.8, h * rng.randf_range(0.55, 0.9), cos(a) * 0.8)), Vector3(0.14, 0.14, 2.4), bark)

func _ferris(p: Vector3, face: Basis):
	var xf := Transform3D(face, p)
	var rad := 13.0
	var hub := Vector3(0, rad + 3.0, 0)
	var yellow := Color(0.86, 0.72, 0.20); var rust := Color(0.50, 0.30, 0.18)
	for k in 20:
		var a0 := TAU * k / 20.0; var a1 := TAU * (k + 1) / 20.0
		var p0 := hub + Vector3(cos(a0) * rad, sin(a0) * rad, 0); var p1 := hub + Vector3(cos(a1) * rad, sin(a1) * rad, 0)
		var mid := (p0 + p1) * 0.5
		var seg := p1 - p0
		_box(st, xf * Transform3D(Basis(Vector3.FORWARD, atan2(seg.y, seg.x)), mid), Vector3(seg.length(), 0.35, 0.35), rust)
		if k % 2 == 0:
			_box(st, xf * Transform3D(Basis(Vector3.FORWARD, a0), hub + Vector3(cos(a0), sin(a0), 0) * rad * 0.5), Vector3(rad, 0.15, 0.15), rust)
			_box(st, xf * Transform3D(Basis(), p0 + Vector3(0, -1.2, 0)), Vector3(1.6, 1.6, 1.6), yellow)
	for sx in [-1.0, 1.0]:
		for sz in [-1.5, 1.5]:
			var foot := Vector3(sx * 6.0, 0, sz)
			var seg2 := hub - foot
			_box(st, xf * Transform3D(Basis.looking_at(seg2.normalized(), Vector3.FORWARD), (foot + hub) * 0.5), Vector3(0.5, 0.5, seg2.length()), rust)

# ---------------------------------------------------------------- Bogota airport
func _runway_light(p: Vector3):
	_box(st, Transform3D(Basis(), p + Vector3(0, 0.4, 0)), Vector3(0.15, 0.8, 0.15), Color(0.3, 0.3, 0.3))
	_box(lit, Transform3D(Basis(), p + Vector3(0, 0.9, 0)), Vector3(0.35, 0.25, 0.35), [Color(0.3, 0.6, 1.0), Color(1.0, 0.9, 0.4), Color(0.3, 1.0, 0.5)][rng.randi() % 3])

func _hangar(p: Vector3, face: Basis, w: float, d: float):
	var xf := Transform3D(face, p)
	var h := 10.0
	_box(st, xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, d), Color(0.78, 0.80, 0.82))
	for k in 6:   # curved roof
		var a0 := PI * k / 6.0; var a1 := PI * (k + 1) / 6.0
		var p0 := Vector3(cos(a0) * w * 0.5, h + sin(a0) * w * 0.22, 0); var p1 := Vector3(cos(a1) * w * 0.5, h + sin(a1) * w * 0.22, 0)
		_box(st, xf * Transform3D(Basis(Vector3.FORWARD, atan2(p1.y - p0.y, p1.x - p0.x)), (p0 + p1) * 0.5), Vector3(p0.distance_to(p1) + 0.2, 0.4, d), Color(0.62, 0.66, 0.70))
	_box(st, xf * Transform3D(Basis(), Vector3(0, h * 0.42, -d * 0.5 - 0.1)), Vector3(w * 0.75, h * 0.8, 0.2), Color(0.36, 0.40, 0.44))   # big door

func _terminal(p: Vector3, face: Basis, w: float, d: float):
	var xf := Transform3D(face, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 5, 0)), Vector3(w * 1.5, 10, d), Color(0.86, 0.86, 0.84))
	_box(st, xf * Transform3D(Basis(), Vector3(0, 6, -d * 0.5 - 0.1)), Vector3(w * 1.45, 6, 0.2), Color(0.30, 0.45, 0.55))   # glass front
	_box(st, xf * Transform3D(Basis(), Vector3(0, 10.4, 0)), Vector3(w * 1.6, 0.8, d * 1.1), Color(0.70, 0.70, 0.70))

func _control_tower(p: Vector3):
	_prism(st, p, 3.0, 2.2, 32.0, 8, Color(0.86, 0.86, 0.84))
	_prism(st, p + Vector3(0, 32, 0), 5.0, 5.5, 4.0, 8, Color(0.25, 0.40, 0.50))
	_prism(st, p + Vector3(0, 36, 0), 5.6, 4.0, 1.2, 8, Color(0.80, 0.80, 0.80))
	_box(lit, Transform3D(Basis(), p + Vector3(0, 38.5, 0)), Vector3(0.6, 0.6, 0.6), Color(1.0, 0.2, 0.2))

func _plane(p: Vector3, b: Basis):
	var white := Color(0.94, 0.94, 0.95); var tail := [Color(0.85, 0.18, 0.2), Color(0.15, 0.35, 0.75), Color(0.95, 0.75, 0.1)][rng.randi() % 3] as Color
	var xf := Transform3D(b, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 4.0, 0)), Vector3(4.0, 4.0, 36.0), white)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 3.5, -1.0)), Vector3(34.0, 0.6, 6.0), white.darkened(0.05))
	_box(st, xf * Transform3D(Basis(), Vector3(0, 8.0, 16.0)), Vector3(0.6, 7.0, 4.0), tail)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 4.5, 16.5)), Vector3(12.0, 0.4, 3.0), white)
	for sx in [-8.0, 8.0]:
		_prism(st, xf * Vector3(sx, 1.6, -2.0), 1.2, 1.2, 1.8, 8, Color(0.5, 0.52, 0.55))
	_box(st, xf * Transform3D(Basis(), Vector3(0, 1.0, -12.0)), Vector3(0.4, 2.0, 0.4), Color(0.2, 0.2, 0.2))   # gear

