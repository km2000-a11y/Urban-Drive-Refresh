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

# ---------------------------------------------------------------- London
func _quad3(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color):
	for v in [a, c, b, a, d, c]:
		s.set_color(col); s.add_vertex(v)

## four-sided roof or spire that follows xf (a _prism with 4 sides would sit at 45 degrees)
func _spire(xf: Transform3D, half: float, h: float, col: Color):
	var top := xf * Vector3(0, h, 0)
	var c := [xf * Vector3(-half, 0, -half), xf * Vector3(half, 0, -half), xf * Vector3(half, 0, half), xf * Vector3(-half, 0, half)]
	for k in 4:
		for v in [c[k], c[(k + 1) % 4], top]:
			st.set_color(col); st.add_vertex(v)

## round disc facing -Z of xf
func _disc(s: SurfaceTool, xf: Transform3D, rad: float, col: Color, sides := 20):
	for k in sides:
		var a0 := TAU * k / sides; var a1 := TAU * (k + 1) / sides
		for v in [xf.origin, xf * Vector3(cos(a0) * rad, sin(a0) * rad, 0), xf * Vector3(cos(a1) * rad, sin(a1) * rad, 0)]:
			s.set_color(col); s.add_vertex(v)

func _terrace(p: Vector3, face: Basis, w: float, d: float):
	var xf := Transform3D(face, p)
	var units := maxi(int(w / 5.5), 2)
	var uw := w / units
	var stucco := rng.randf() < 0.35
	var h := rng.randf_range(11.0, 15.0)
	var brick := [Color(0.56, 0.42, 0.30), Color(0.50, 0.30, 0.23), Color(0.62, 0.49, 0.35), Color(0.44, 0.27, 0.21)][rng.randi() % 4] as Color
	var white := Color(0.80, 0.79, 0.75)
	var col := white if stucco else brick
	var slate := Color(0.25, 0.27, 0.31)
	_box(st, xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, d), col)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 1.9, -d * 0.5 - 0.06)), Vector3(w, 3.8, 0.12), white)                 # white ground floor
	_box(st, xf * Transform3D(Basis(), Vector3(0, h, -0.15)), Vector3(w + 0.3, 0.5, d + 0.3), white)                     # cornice
	_box(st, xf * Transform3D(Basis(), Vector3(0, h + 1.3, 0.6)), Vector3(w - 0.3, 2.2, d - 2.4), slate)                 # slate attic
	for u in units:
		var x := (u - (units - 1) * 0.5) * uw
		var ux := xf * Transform3D(Basis(), Vector3(x, 0, 0))
		var door := [Color(0.06, 0.06, 0.07), Color(0.55, 0.08, 0.10), Color(0.08, 0.17, 0.34), Color(0.07, 0.25, 0.17)][rng.randi() % 4] as Color
		_box(st, ux * Transform3D(Basis(), Vector3(-uw * 0.25, 1.35, -d * 0.5 - 0.14)), Vector3(1.2, 2.5, 0.12), door)
		_box(lit, ux * Transform3D(Basis(), Vector3(-uw * 0.25, 2.85, -d * 0.5 - 0.14)), Vector3(1.2, 0.4, 0.12), Color(1.0, 0.85, 0.58))
		for fl in int((h - 1.0) / 3.4):
			for cx in [-0.25, 0.25]:
				if fl == 0 and cx < 0.0: continue
				var on := rng.randf() < 0.22
				var wp := Vector3(cx * uw, 2.0 + fl * 3.4, -d * 0.5 - 0.1)
				_box(st, ux * Transform3D(Basis(), wp), Vector3(1.6, 2.3, 0.12), white)
				_box(lit if on else st, ux * Transform3D(Basis(), wp), Vector3(1.25, 1.95, 0.2), Color(1.0, 0.84, 0.56) if on else Color(0.13, 0.16, 0.20))
		# chimney stack with pots between the houses
		var ch := ux * Transform3D(Basis(), Vector3(uw * 0.5 - 0.5, h + 2.6, 0.6))
		_box(st, ch, Vector3(0.9, 3.4, 2.4), brick.darkened(0.1))
		for z in [-0.7, 0.0, 0.7]:
			_box(st, ch * Transform3D(Basis(), Vector3(0, 2.0, z)), Vector3(0.35, 0.8, 0.35), Color(0.70, 0.40, 0.26))

func _office(p: Vector3, face: Basis, w: float, d: float, h: float):
	var xf := Transform3D(face, p)
	var stone := [Color(0.66, 0.64, 0.58), Color(0.58, 0.57, 0.54), Color(0.44, 0.50, 0.56)][rng.randi() % 3] as Color
	_box(st, xf * Transform3D(Basis(), Vector3(0, h * 0.5, 0)), Vector3(w, h, d), stone)
	_box(st, xf * Transform3D(Basis(), Vector3(0, h + 0.4, 0)), Vector3(w + 0.6, 0.8, d + 0.6), stone.darkened(0.15))
	_windows(st, xf, w, h, d, 1.0, 0.28, Color(0.16, 0.21, 0.27), Color(1.0, 0.88, 0.66))

func _bus(p: Vector3, b: Basis):
	var red := Color(0.80, 0.07, 0.08); var glass := Color(0.12, 0.14, 0.17)
	var xf := Transform3D(b, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 2.35, 0)), Vector3(2.5, 4.0, 10.0), red)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 4.4, 0)), Vector3(2.3, 0.15, 9.8), Color(0.90, 0.90, 0.88))
	_box(st, xf * Transform3D(Basis(), Vector3(0, 1.75, 0)), Vector3(2.56, 0.9, 9.0), glass)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 3.45, 0)), Vector3(2.56, 0.85, 9.4), glass)
	for z in [-5.0, 5.0]:
		_box(st, xf * Transform3D(Basis(), Vector3(0, 1.75, z)), Vector3(2.2, 1.2, 0.1), glass)
		_box(st, xf * Transform3D(Basis(), Vector3(0, 3.45, z)), Vector3(2.2, 0.85, 0.1), glass)
	_box(lit, xf * Transform3D(Basis(), Vector3(0, 2.65, -5.05)), Vector3(1.6, 0.4, 0.1), Color(1.0, 0.72, 0.25))
	for z in [-3.2, 3.0]:
		_box(st, xf * Transform3D(Basis(), Vector3(0, 0.5, z)), Vector3(2.54, 1.0, 1.0), Color(0.05, 0.05, 0.06))

func _taxi(p: Vector3, b: Basis):
	var black := Color(0.05, 0.05, 0.06)
	var xf := Transform3D(b, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 0.75, 0)), Vector3(1.8, 0.8, 4.5), black)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 1.45, 0.3)), Vector3(1.55, 0.7, 2.6), Color(0.16, 0.19, 0.22))
	_box(st, xf * Transform3D(Basis(), Vector3(0, 1.84, 0.3)), Vector3(1.6, 0.1, 2.5), black)
	_box(lit, xf * Transform3D(Basis(), Vector3(0, 2.0, -0.6)), Vector3(0.7, 0.22, 0.25), Color(1.0, 0.70, 0.22))
	for z in [-1.4, 1.4]:
		_box(st, xf * Transform3D(Basis(), Vector3(0, 0.35, z)), Vector3(1.84, 0.7, 0.7), Color(0.10, 0.10, 0.11))

func _phone_box(p: Vector3, face: Basis):
	var red := Color(0.78, 0.06, 0.08)
	var xf := Transform3D(face, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 1.25, 0)), Vector3(1.0, 2.5, 1.0), red)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 2.6, 0)), Vector3(0.8, 0.25, 0.8), red)
	for k in 4:
		var side := xf * Transform3D(Basis(Vector3.UP, PI * 0.5 * k), Vector3(0, 0, 0))
		_box(lit, side * Transform3D(Basis(), Vector3(0, 1.2, -0.5)), Vector3(0.7, 1.7, 0.04), Color(0.80, 0.80, 0.70))
		_box(st, side * Transform3D(Basis(), Vector3(0, 1.2, -0.53)), Vector3(0.05, 1.7, 0.04), red)
		for j in 4:
			_box(st, side * Transform3D(Basis(), Vector3(0, 0.62 + j * 0.4, -0.53)), Vector3(0.7, 0.05, 0.04), red)

func _london_tree(p: Vector3):
	_box(st, Transform3D(Basis(), p + Vector3(0, 2.2, 0)), Vector3(0.4, 4.4, 0.4), Color(0.50, 0.46, 0.38))
	for k in 3:
		_box(st, Transform3D(Basis(Vector3.UP, rng.randf() * PI), p + Vector3(0, 5.0 + k * 1.5, 0)), Vector3(4.0 - k * 0.8, 1.9, 4.0 - k * 0.8), Color(0.25, 0.38, 0.18).lightened(k * 0.04))

func _clock_tower(p: Vector3):
	var stone := Color(0.62, 0.52, 0.34); var dark := stone.darkened(0.3); var roof := Color(0.22, 0.26, 0.28); var gold := Color(0.82, 0.66, 0.28)
	_box(st, Transform3D(Basis(), p + Vector3(0, 24, 0)), Vector3(11, 48, 11), stone)
	for k in 4:
		var side := Transform3D(Basis(Vector3.UP, PI * 0.5 * k), p)
		for x in [-5.2, -2.6, 0.0, 2.6, 5.2]:
			_box(st, side * Transform3D(Basis(), Vector3(x, 24, -5.6)), Vector3(0.6, 48, 0.4), stone.lightened(0.08))
		for x in [-3.9, -1.3, 1.3, 3.9]:
			for y in 5:
				_box(st, side * Transform3D(Basis(), Vector3(x, 8.0 + y * 8.4, -5.55)), Vector3(0.9, 5.5, 0.2), dark)
		# the clock
		_box(st, side * Transform3D(Basis(), Vector3(0, 53.5, -6.35)), Vector3(10.4, 10.4, 0.3), gold)
		_disc(lit, side * Transform3D(Basis(), Vector3(0, 53.5, -6.56)), 4.5, Color(1.0, 0.95, 0.78))
		_disc(st, side * Transform3D(Basis(), Vector3(0, 53.5, -6.60)), 0.5, Color(0.08, 0.08, 0.10))
		for m in 12:
			var a := TAU * m / 12.0
			_box(st, side * Transform3D(Basis(Vector3.BACK, a), Vector3(-sin(a) * 3.9, 53.5 + cos(a) * 3.9, -6.6)), Vector3(0.25, 0.9, 0.06), Color(0.08, 0.08, 0.10))
		for hand in [[-0.9, 2.4, 0.45], [2.1, 3.6, 0.3]]:   # ten to two
			var a2: float = hand[0]
			_box(st, side * Transform3D(Basis(Vector3.BACK, a2), Vector3(-sin(a2), cos(a2), 0) * hand[1] * 0.5 + Vector3(0, 53.5, -6.64)), Vector3(hand[2], hand[1], 0.06), Color(0.08, 0.08, 0.10))
		for x in [-3.0, 0.0, 3.0]:                           # belfry openings
			_box(st, side * Transform3D(Basis(), Vector3(x, 62.8, -5.4)), Vector3(1.7, 5.0, 0.3), Color(0.10, 0.10, 0.11))
	_box(st, Transform3D(Basis(), p + Vector3(0, 53.5, 0)), Vector3(12.4, 12, 12.4), stone)
	_box(st, Transform3D(Basis(), p + Vector3(0, 62.8, 0)), Vector3(10.6, 7, 10.6), stone)
	_spire(Transform3D(Basis(), p + Vector3(0, 66.3, 0)), 6.0, 10.0, roof)
	_box(st, Transform3D(Basis(), p + Vector3(0, 73.0, 0)), Vector3(4.2, 4.0, 4.2), gold)
	_spire(Transform3D(Basis(), p + Vector3(0, 75.0, 0)), 2.6, 14.0, roof)
	for c in [Vector3(-5.6, 59, -5.6), Vector3(5.6, 59, -5.6), Vector3(-5.6, 59, 5.6), Vector3(5.6, 59, 5.6)]:
		_spire(Transform3D(Basis(), p + c), 0.8, 7.0, gold)

## long gothic riverside building; its long side runs along Z
func _palace(p: Vector3, length: float):
	var stone := Color(0.60, 0.51, 0.35)
	_box(st, Transform3D(Basis(), p + Vector3(0, 10, 0)), Vector3(34, 20, length), stone)
	_box(st, Transform3D(Basis(), p + Vector3(0, 22, 0)), Vector3(26, 5, length - 6), Color(0.30, 0.33, 0.36))
	for sx in [-1.0, 1.0]:
		for k in int(length / 6.0) + 1:
			var z := -length * 0.5 + k * 6.0
			_box(st, Transform3D(Basis(), p + Vector3(sx * 17.4, 11, z)), Vector3(1.2, 22, 1.2), stone.lightened(0.08))
			_spire(Transform3D(Basis(), p + Vector3(sx * 17.4, 22, z)), 0.8, 4.0, stone)
			for y in 3:
				var on := rng.randf() < 0.3
				_box(lit if on else st, Transform3D(Basis(), p + Vector3(sx * 17.1, 4.0 + y * 5.8, z + 3.0)), Vector3(0.3, 4.0, 2.2), Color(1.0, 0.82, 0.52) if on else Color(0.16, 0.16, 0.18))
	# square tower at the far end
	var t := p + Vector3(0, 0, length * 0.5 + 9)
	_box(st, Transform3D(Basis(), t + Vector3(0, 32, 0)), Vector3(20, 64, 20), stone)
	for c in [Vector3(-9.5, 0, -9.5), Vector3(9.5, 0, -9.5), Vector3(-9.5, 0, 9.5), Vector3(9.5, 0, 9.5)]:
		_prism(st, t + c, 2.2, 2.2, 68, 8, stone.lightened(0.06))
		_prism(st, t + c + Vector3(0, 68, 0), 2.4, 0.0, 9, 8, Color(0.30, 0.33, 0.36))

## big observation wheel; it turns in the plane of xf's X axis
func _wheel(p: Vector3, face: Basis, rad: float):
	var xf := Transform3D(face, p)
	var white := Color(0.90, 0.92, 0.95)
	var hub := Vector3(0, rad + 6.0, 0)
	var sides := 32
	for k in sides:
		var a0 := TAU * k / sides; var a1 := TAU * (k + 1) / sides
		var d0 := Vector3(cos(a0), sin(a0), 0); var d1 := Vector3(cos(a1), sin(a1), 0)
		for ring in [[rad, 1.4, 0.7], [rad - 3.0, -1.4, 0.45], [rad - 3.0, 1.4, 0.45]]:
			var p0: Vector3 = hub + d0 * ring[0]; var p1: Vector3 = hub + d1 * ring[0]
			var seg := p1 - p0
			_box(st, xf * Transform3D(Basis(Vector3.BACK, atan2(seg.y, seg.x)), (p0 + p1) * 0.5 + Vector3(0, 0, ring[1] if ring[0] < rad else 0.0)), Vector3(seg.length() + 0.1, ring[2], ring[2]), white)
		_box(st, xf * Transform3D(Basis(Vector3.BACK, a0), hub + d0 * (rad - 1.5)), Vector3(3.2, 0.25, 2.6), white)
		if k % 2 == 0:
			_box(st, xf * Transform3D(Basis(Vector3.BACK, a0), hub + d0 * rad * 0.5), Vector3(rad, 0.12, 0.12), white.darkened(0.2))
		# glass cabins outside the rim
		_box(st, xf * Transform3D(Basis(), hub + d0 * (rad + 2.0)), Vector3(3.0, 2.2, 4.4), Color(0.42, 0.55, 0.64))
		_box(lit, xf * Transform3D(Basis(), hub + d0 * (rad + 2.0) + Vector3(0, -1.2, 0)), Vector3(3.0, 0.25, 4.4), Color(0.55, 0.80, 1.0))
	_box(st, xf * Transform3D(Basis(), hub), Vector3(3.0, 3.0, 9.0), white)
	for sx in [-1.0, 1.0]:      # A-frame on the bank side only
		var foot := Vector3(sx * 16.0, 0, -15.0)
		var top := hub + Vector3(0, 0, -4.0)
		var leg := top - foot
		_box(st, xf * Transform3D(Basis.looking_at(leg.normalized(), Vector3.RIGHT), (foot + top) * 0.5), Vector3(1.8, 1.8, leg.length()), white)

func _cathedral(p: Vector3, face: Basis):
	var stone := Color(0.68, 0.66, 0.60); var lead := Color(0.46, 0.51, 0.55); var gold := Color(0.86, 0.70, 0.30)
	var xf := Transform3D(face, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 11, 8)), Vector3(28, 22, 78), stone)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 11, 14)), Vector3(62, 22, 24), stone)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 22.6, 8)), Vector3(29.5, 1.2, 79.5), stone.darkened(0.12))
	_box(st, xf * Transform3D(Basis(), Vector3(0, 22.6, 14)), Vector3(63.5, 1.2, 25.5), stone.darkened(0.12))
	for sx in [-1.0, 1.0]:
		for k in 9:
			_box(st, xf * Transform3D(Basis(), Vector3(sx * 14.1, 12, -26 + k * 8.4)), Vector3(0.3, 9, 2.4), Color(0.20, 0.22, 0.25))
		var t := xf * Vector3(sx * 12.0, 0, -30)            # west towers
		_box(st, xf * Transform3D(Basis(), Vector3(sx * 12.0, 16, -30)), Vector3(9, 32, 9), stone)
		_prism(st, t + Vector3(0, 32, 0), 3.8, 3.4, 8, 10, stone.lightened(0.05))
		_dome(st, t + Vector3(0, 40, 0), 3.4, lead, 10, 4)
		_prism(st, t + Vector3(0, 43.2, 0), 0.4, 0.0, 3.0, 6, gold)
	for row in 2:                                           # two rows of columns over the steps
		for k in 6:
			_prism(st, xf * Vector3(-6.5 + k * 2.6, 1.0 + row * 10.5, -34.5), 0.65, 0.55, 9.5, 8, stone.lightened(0.08))
		_box(st, xf * Transform3D(Basis(), Vector3(0, 11.0 + row * 10.5, -33.5)), Vector3(16, 1.0, 4.5), stone)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 0.5, -36)), Vector3(22, 1.0, 9), stone.darkened(0.08))
	var c := xf * Vector3(0, 22, 14)
	_prism(st, c, 16, 16, 7, 24, stone)
	for k in 24:
		var a := TAU * k / 24.0
		_prism(st, c + Vector3(cos(a) * 14.5, 7, sin(a) * 14.5), 0.7, 0.7, 11, 6, stone.lightened(0.08))
	_prism(st, c + Vector3(0, 7, 0), 12.5, 12.5, 11, 24, stone.darkened(0.1))
	_prism(st, c + Vector3(0, 18, 0), 15.4, 15.4, 1.4, 24, stone)
	_prism(st, c + Vector3(0, 19.4, 0), 12.8, 12.8, 5, 24, stone)
	_dome(st, c + Vector3(0, 24.4, 0), 13.0, lead, 24, 8)
	_prism(st, c + Vector3(0, 37, 0), 2.6, 2.3, 7, 10, stone)
	_dome(st, c + Vector3(0, 44, 0), 2.4, lead, 10, 3)
	_prism(st, c + Vector3(0, 46.2, 0), 0.4, 0.0, 5.0, 6, gold)

func _column(p: Vector3):
	var stone := Color(0.72, 0.70, 0.64); var bronze := Color(0.20, 0.22, 0.20)
	_box(st, Transform3D(Basis(), p + Vector3(0, 0.3, 0)), Vector3(26, 0.6, 26), stone.lightened(0.1))
	_box(st, Transform3D(Basis(), p + Vector3(0, 4, 0)), Vector3(8, 8, 8), stone)
	_prism(st, p + Vector3(0, 8, 0), 2.0, 1.6, 36, 14, stone.lightened(0.06))
	_box(st, Transform3D(Basis(), p + Vector3(0, 45, 0)), Vector3(5, 2, 5), stone)
	_prism(st, p + Vector3(0, 46, 0), 0.9, 0.7, 4.6, 8, stone.darkened(0.15))
	_box(st, Transform3D(Basis(), p + Vector3(0, 51.2, 0)), Vector3(1.1, 1.3, 1.1), stone.darkened(0.15))
	for c in [Vector3(-9, 0, -9), Vector3(9, 0, -9), Vector3(-9, 0, 9), Vector3(9, 0, 9)]:   # bronze lions
		_box(st, Transform3D(Basis(), p + c + Vector3(0, 1.4, 0)), Vector3(3, 2.2, 5.4), stone)
		_box(st, Transform3D(Basis(), p + c + Vector3(0, 3.2, 0.3)), Vector3(1.7, 1.5, 4.0), bronze)
		_box(st, Transform3D(Basis(), p + c + Vector3(0, 4.4, -1.6)), Vector3(1.7, 1.9, 1.6), bronze)

## corner building wrapped in big colour screens
func _circus_screens(p: Vector3, face: Basis):
	var xf := Transform3D(face, p)
	_box(st, xf * Transform3D(Basis(), Vector3(0, 12, 0)), Vector3(46, 24, 18), Color(0.76, 0.73, 0.66))
	_box(st, xf * Transform3D(Basis(), Vector3(0, 25.5, 0)), Vector3(42, 3, 15), Color(0.28, 0.30, 0.34))
	_box(st, xf * Transform3D(Basis(), Vector3(0, 14, -9.2)), Vector3(42, 17, 0.6), Color(0.06, 0.06, 0.08))
	var cols := [Color(0.95, 0.15, 0.25), Color(0.15, 0.55, 1.0), Color(1.0, 0.75, 0.15), Color(0.65, 0.25, 0.95), Color(0.15, 0.85, 0.60), Color(0.95, 0.95, 1.0)]
	var k := 0
	for x in [-13.6, 0.0, 13.6]:
		for y in [9.8, 18.2]:
			var c: Color = cols[k]; k += 1
			_box(lit, xf * Transform3D(Basis(), Vector3(x, y, -9.6)), Vector3(13.0, 7.8, 0.3), c.darkened(0.25))
			for b in 4:     # abstract bars, no real adverts
				_box(lit, xf * Transform3D(Basis(), Vector3(x - 4.8 + b * 3.2, y - 1.0 + rng.randf() * 1.4, -9.8)), Vector3(1.6, 2.0 + rng.randf() * 3.0, 0.2), c.lightened(0.45))

## bridge with two gothic towers the road drives through. xf: middle of the bridge, -Z along the road
func _tower_bridge(xf: Transform3D, road_w: float, span: float):
	var stone := Color(0.60, 0.56, 0.47); var slate := Color(0.13, 0.16, 0.20); var blue := Color(0.22, 0.50, 0.70); var white := Color(0.90, 0.93, 0.95)
	var inner := road_w * 0.5 + 1.8                         # clear of the walls and lamps
	var pier := 5.0
	var full := (inner + pier) * 2.0
	for sz in [-1.0, 1.0]:
		var t := xf * Transform3D(Basis(), Vector3(0, 0, sz * span * 0.5))
		_box(st, t * Transform3D(Basis(), Vector3(0, -2.4, 0)), Vector3(full + 8, 3.4, 20), stone.darkened(0.25))
		for sx in [-1.0, 1.0]:
			_box(st, t * Transform3D(Basis(), Vector3(sx * (inner + pier * 0.5), 5, 0)), Vector3(pier, 10, 12), stone)
			for y in 4:
				_box(st if y % 2 == 0 else lit, t * Transform3D(Basis(), Vector3(sx * (inner + pier * 0.5), 14.0 + y * 6.0, 0)), Vector3(1.8, 3.6, 12.4), Color(0.16, 0.18, 0.22) if y % 2 == 0 else Color(1.0, 0.82, 0.52))
			for z in [-6.0, 6.0]:
				var c := t * Vector3(sx * (inner + pier), 0, z)
				_prism(st, c, 1.8, 1.6, 42, 8, stone.lightened(0.07))
				_prism(st, c + Vector3(0, 42, 0), 2.0, 0.0, 9, 8, slate)
		_box(st, t * Transform3D(Basis(), Vector3(0, 23.5, 0)), Vector3(full, 27, 12), stone)       # above the arch
		for k in 5:
			_box(st if k % 2 == 0 else lit, t * Transform3D(Basis(), Vector3((k - 2) * 3.0, 22, 0)), Vector3(1.6, 9.0, 12.3), Color(0.16, 0.18, 0.22) if k % 2 == 0 else Color(1.0, 0.82, 0.52))
		_box(st, t * Transform3D(Basis(), Vector3(0, 37.4, 0)), Vector3(full + 1, 0.9, 13), stone.darkened(0.12))
		_spire(t * Transform3D(Basis.from_scale(Vector3(full / 14.0, 1, 1)), Vector3(0, 37.8, 0)), 5.6, 15, slate)
	# high walkways between the towers
	for sx in [-1.0, 1.0]:
		for y in [31.0, 34.5]:
			_box(st, xf * Transform3D(Basis(), Vector3(sx * (inner + 1.5), y, 0)), Vector3(2.6, 0.6, span - 12), blue)
		var bays := int((span - 12) / 5.0)
		for k in bays + 1:
			_box(st, xf * Transform3D(Basis(), Vector3(sx * (inner + 1.5), 32.7, -(span - 12) * 0.5 + k * (span - 12) / bays)), Vector3(2.4, 3.2, 0.4), white)
		# chains sweeping down from the towers to the banks
		for sz in [-1.0, 1.0]:
			var prev := Vector3.ZERO
			for k in 13:
				var u := k / 12.0
				var q := Vector3(sx * (inner + 0.6), 2.0 + 27.0 * pow(1.0 - u, 2.0), sz * (span * 0.5 + 6.0 + u * 44.0))
				if k > 0:
					var seg := q - prev
					_box(st, xf * Transform3D(Basis.looking_at(seg.normalized(), Vector3.UP), (q + prev) * 0.5), Vector3(0.7, 1.0, seg.length() + 0.2), blue)
					_box(st, xf * Transform3D(Basis(), Vector3(q.x, q.y * 0.5, q.z)), Vector3(0.2, q.y, 0.2), white)
				prev = q

func _city_skyline(p: Vector3, kind: int, h: float):
	var glass := Color(0.36, 0.46, 0.54)
	match kind:
		0:      # bullet
			var prev := 13.0
			for k in 8:
				var r := 15.0 * sqrt(maxf(1.0 - pow(absf(k + 1 - 3.0) / 5.4, 2.0), 0.0))
				_prism(st, p + Vector3(0, h * k / 8.0, 0), prev, r, h / 8.0, 16, glass.darkened(0.12) if k % 2 == 0 else glass)
				prev = r
		1:      # tapering glass spike
			_spire(Transform3D(Basis(Vector3.UP, 0.4), p), 20.0, h, glass.lightened(0.12))
		_:      # plain slab with a lit crown
			_box(st, Transform3D(Basis(), p + Vector3(0, h * 0.5, 0)), Vector3(28, h, 24), glass.darkened(rng.randf() * 0.25))
			for k in int(h / 8.0):
				_box(st, Transform3D(Basis(), p + Vector3(0, 6 + k * 8.0, 0)), Vector3(28.3, 1.2, 24.3), Color(0.62, 0.66, 0.70))
			_box(lit, Transform3D(Basis(), p + Vector3(0, h + 0.5, 0)), Vector3(20, 1.0, 16), Color(0.75, 0.88, 1.0))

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

