extends RefCounted
## Builds the ramp truck and the breakable roadside props out of simple coloured
## shapes. Every prop is a handful of pieces: whole() is all of them as one mesh,
## pieces() is the same thing ready to fly apart (see Race/obstacles.gd).
## Sizes are in metres; SIZE turns them into the game's smaller cars' scale.
## A prop stands on y = 0 and its front faces +Z, towards oncoming drivers.

const SIZE := 0.5

const WHITE := Color(0.93, 0.93, 0.90)
const RED := Color(0.80, 0.10, 0.09)
const YELLOW := Color(0.98, 0.76, 0.08)
const BLACK := Color(0.07, 0.07, 0.08)
const STEEL := Color(0.55, 0.57, 0.60)
const DARK := Color(0.20, 0.21, 0.23)
const WOOD := Color(0.66, 0.47, 0.28)
const WOOD_DARK := Color(0.47, 0.32, 0.19)
const LEAF := Color(0.20, 0.46, 0.20)
const ORANGE := Color(0.95, 0.48, 0.08)
const BLUE := Color(0.08, 0.27, 0.62)

const LETTERS := {
	"S": ["###", "#..", "###", "..#", "###"],
	"T": ["###", ".#.", ".#.", ".#.", ".#."],
	"O": ["###", "#.#", "#.#", "#.#", "###"],
	"P": ["###", "#.#", "###", "#..", "#.."],
	"I": ["###", ".#.", ".#.", ".#.", "###"],
}
## Russian capitals, seven rows high; the rows above that are the dots of Ё, the one below a tail.
const CYRILLIC := {
	"А": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"В": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
	"Д": ["..###.", ".#..#.", ".#..#.", ".#..#.", ".#..#.", ".#..#.", "######", "#....#"],
	"Е": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
	"Ё": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
	"З": [".###.", "#...#", "....#", "..##.", "....#", "#...#", ".###."],
	"Н": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"П": ["#####", "#...#", "#...#", "#...#", "#...#", "#...#", "#...#"],
	"Р": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
	"Щ": ["#.#.#.", "#.#.#.", "#.#.#.", "#.#.#.", "#.#.#.", "#.#.#.", "######", ".....#"],
	"Ъ": ["##....", ".#....", ".#....", ".###..", ".#..#.", ".#..#.", ".###.."],
}

const GATE_ARM := 3.6                # m, parking barrier's arm before SIZE

## The ramp: RAMP_LENGTH along the road, RAMP_WIDTH across, rising to RAMP_HEIGHT. In game units.
const RAMP_LENGTH := 7.0
const RAMP_WIDTH := 2.3
const RAMP_HEIGHT := 1.55
const TRUCK_AXLES := [-2.75, -3.45, -6.15]
const TRUCK_WHEEL := 0.26            # radius

static var _cache := {}
static var _material: StandardMaterial3D


## All the coloured triangles of one piece.
class Piece:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()

	func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, color: Color) -> void:
		if (b - a).cross(c - a).dot(n) > 0.0:      # Godot draws clockwise faces
			var t := b
			b = c
			c = t
		points.append_array([a, b, c])
		normals.append_array([n, n, n])
		colors.append_array([color, color, color])

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, color: Color) -> void:
		tri(a, b, c, n, color)
		tri(a, c, d, n, color)

	func box(size: Vector3, at: Vector3, color: Color, turn := Basis.IDENTITY) -> void:
		var h := size * 0.5
		for axis in 3:
			var u := (axis + 1) % 3
			var v := (axis + 2) % 3
			for side: float in [-1.0, 1.0]:
				var n := Vector3.ZERO
				n[axis] = side
				var corners: Array[Vector3] = []
				for uv: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
					var p := Vector3.ZERO
					p[axis] = side * h[axis]
					p[u] = uv.x * h[u]
					p[v] = uv.y * h[v]
					corners.append(at + turn * p)
				quad(corners[0], corners[1], corners[2], corners[3], turn * n, color)

	## Round bar, disc or cone standing along its own Y.
	func rod(radius: float, height: float, at: Vector3, color: Color, turn := Basis.IDENTITY, sides := 8, top := -1.0) -> void:
		if top < 0.0:
			top = radius
		for i in sides:
			var a := TAU * i / sides
			var b := TAU * (i + 1) / sides
			var da := Vector3(cos(a), 0.0, sin(a))
			var db := Vector3(cos(b), 0.0, sin(b))
			var up := Vector3.UP * height * 0.5
			var n := ((da + db) * height + Vector3.UP * (radius - top) * 2.0).normalized()
			quad(at + turn * (da * radius - up), at + turn * (db * radius - up),
					at + turn * (db * top + up), at + turn * (da * top + up), turn * n, color)
			if top > 0.0:
				tri(at + turn * up, at + turn * (da * top + up), at + turn * (db * top + up), turn * Vector3.UP, color)
			tri(at - turn * up, at + turn * (da * radius - up), at + turn * (db * radius - up), turn * Vector3.DOWN, color)

	## A side view (x = along Z, y = up; convex) pulled out to `width` across X.
	func slab(outline: PackedVector2Array, width: float, x: float, color: Color) -> void:
		var mid := Vector2.ZERO
		for p in outline:
			mid += p / outline.size()
		for i in outline.size():
			var p := outline[i]
			var q := outline[(i + 1) % outline.size()]
			var n := Vector2(q.y - p.y, p.x - q.x).normalized()
			if n.dot((p + q) * 0.5 - mid) < 0.0:
				n = -n
			var l := x - width * 0.5
			var r := x + width * 0.5
			quad(Vector3(l, p.y, p.x), Vector3(r, p.y, p.x), Vector3(r, q.y, q.x), Vector3(l, q.y, q.x), Vector3(0, n.y, n.x), color)
			for side: float in [-1.0, 1.0]:
				var sx := x + side * width * 0.5
				tri(Vector3(sx, mid.y, mid.x), Vector3(sx, p.y, p.x), Vector3(sx, q.y, q.x), Vector3(side, 0, 0), color)

	func text(word: String, at: Vector3, height: float, color: Color) -> void:
		var dot := height / 5.0
		var x := at.x - (word.length() * 4 - 1) * dot * 0.5
		for letter in word:
			var rows: Array = LETTERS[letter]
			for r in 5:
				for c in 3:
					if rows[r][c] == "#":
						box(Vector3(dot, dot, 0.02), Vector3(x + (c + 0.5) * dot, at.y + (2 - r) * dot, at.z), color)
			x += dot * 4.0

	## One line of CYRILLIC, painted flat on a board facing +Z. `height` is a capital's.
	func russian(word: String, at: Vector3, height: float, color: Color) -> void:
		var dot := height / 7.0
		var wide := -1
		for letter in word:
			wide += (CYRILLIC[letter][0] as String).length() + 1
		var x := at.x - wide * dot * 0.5
		for letter in word:
			var rows: Array = CYRILLIC[letter]
			for r in rows.size():
				_run(rows[r], x, at.y + (3.5 - r) * dot, at.z, dot, color)
			if letter == "Ё":
				_run(".#.#.", x, at.y + 5.5 * dot, at.z, dot, color)
			x += ((rows[0] as String).length() + 1) * dot

	## Each unbroken stretch of # in a row of dots becomes one rectangle.
	func _run(row: String, x: float, top: float, z: float, dot: float, color: Color) -> void:
		var c := 0
		while c < row.length():
			if row[c] != "#":
				c += 1
				continue
			var from := c
			while c < row.length() and row[c] == "#":
				c += 1
			var l := x + from * dot
			var r := x + c * dot
			quad(Vector3(l, top, z), Vector3(r, top, z), Vector3(r, top - dot, z), Vector3(l, top - dot, z), Vector3.BACK, color)

	func mesh(offset: Vector3, scale: float) -> ArrayMesh:
		var moved := PackedVector3Array()
		for p in points:
			moved.append((p - offset) * scale)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = moved
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return out


static func material() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.vertex_color_use_as_albedo = true
		_material.vertex_color_is_srgb = true
		_material.roughness = 0.75
	return _material


## {"whole": ArrayMesh, "pieces": [[mesh, place, half height], ...], "height": top, "reach": radius}
static func model(kind: String) -> Dictionary:
	if _cache.has(kind):
		return _cache[kind]
	var parts := _build(kind)
	var all := Piece.new()
	var pieces := []
	for part: Piece in parts:
		all.points.append_array(part.points)
		all.normals.append_array(part.normals)
		all.colors.append_array(part.colors)
		var low := part.points[0]
		var high := low
		for p in part.points:
			low = low.min(p)
			high = high.max(p)
		var mid := (low + high) * 0.5
		var half := (high - low) * 0.5
		pieces.append([part.mesh(mid, SIZE), mid * SIZE, minf(half.x, minf(half.y, half.z)) * SIZE])
	var whole := all.mesh(Vector3.ZERO, SIZE)
	var box := whole.get_aabb()
	_cache[kind] = {
		"whole": whole, "pieces": pieces, "height": box.end.y,
		"reach": maxf(maxf(-box.position.x, box.end.x), maxf(-box.position.z, box.end.z)),
	}
	return _cache[kind]


static func _build(kind: String) -> Array:
	var name := kind.get_slice(":", 0)
	var accent := Color(kind.get_slice(":", 1)) if ":" in kind else RED
	match name:
		"barrier": return _barrier()
		"barricade": return _barricade()
		"crate": return _crate()
		"chair": return _chair(accent)
		"table": return _table(accent)
		"stall": return _stall(accent)
		"stop_sign": return _stop_sign()
		"turn_left": return _turn_sign(-1.0)
		"turn_right": return _turn_sign(1.0)
		"beach_chair": return _beach_chair(accent)
		"parasol": return _parasol(accent)
		"tyres": return _tyres()
		"pit_stand": return _pit_stand()
		"gate_left": return _gate(-1.0)
		"gate_right": return _gate(1.0)
		"no_entry": return _no_entry()
	push_error("Unknown prop: " + kind)
	return [Piece.new()]


static func _some(count: int) -> Array:
	var out := []
	for i in count:
		out.append(Piece.new())
	return out


## Water-filled plastic barrier, red and white.
static func _barrier() -> Array:
	var out := _some(3)
	var side := PackedVector2Array([Vector2(-0.28, 0), Vector2(-0.28, 0.15), Vector2(-0.12, 0.45), Vector2(-0.09, 0.9),
			Vector2(0.09, 0.9), Vector2(0.12, 0.45), Vector2(0.28, 0.15), Vector2(0.28, 0)])
	for i in 3:
		(out[i] as Piece).slab(side, 0.62, (i - 1) * 0.63, WHITE if i == 1 else RED)
	return out


## Striped wooden road block on two trestles, with a warning lamp.
static func _barricade() -> Array:
	var out := _some(5)
	for i in 3:
		for k in 6:
			(out[i] as Piece).box(Vector3(0.36, 0.2, 0.05), Vector3((k - 2.5) * 0.36, 0.38 + i * 0.3, 0.0), RED if (k + i) % 2 == 0 else WHITE)
	for s in 2:
		var x := -0.8 if s == 0 else 0.8
		for lean: float in [-0.25, 0.25]:
			(out[3 + s] as Piece).box(Vector3(0.07, 1.15, 0.07), Vector3(x, 0.55, -lean * 0.9), WOOD_DARK, Basis(Vector3.RIGHT, lean))
	(out[4] as Piece).rod(0.09, 0.18, Vector3(0.8, 1.2, 0), YELLOW)
	return out


static func _crate() -> Array:
	var out := _some(5)
	var h := 0.45
	(out[0] as Piece).box(Vector3(0.84, 0.84, 0.84), Vector3(0, h, 0), WOOD_DARK)
	for s in 4:
		var turn := Basis(Vector3.UP, s * PI * 0.5)
		var face: Piece = out[1 + s]
		for y: float in [0.06, 0.84]:
			face.box(Vector3(0.9, 0.12, 0.05), turn * Vector3(0, 0, 0.44) + Vector3.UP * y, WOOD, turn)
		for x: float in [-0.39, 0.39]:
			face.box(Vector3(0.12, 0.7, 0.05), turn * Vector3(x, 0, 0.44) + Vector3.UP * h, WOOD, turn)
		face.box(Vector3(0.1, 0.92, 0.04), turn * Vector3(0, 0, 0.43) + Vector3.UP * h, WOOD, turn * Basis(Vector3.BACK, 0.75))
	(out[1] as Piece).box(Vector3(0.9, 0.05, 0.9), Vector3(0, 0.885, 0), WOOD)
	return out


static func _chair(color: Color) -> Array:
	var out := _some(3)
	(out[0] as Piece).box(Vector3(0.46, 0.05, 0.46), Vector3(0, 0.46, 0), color)
	for y: float in [0.68, 0.86]:
		(out[1] as Piece).box(Vector3(0.46, 0.12, 0.04), Vector3(0, y, -0.22), color)
	for x: float in [-0.2, 0.2]:
		(out[1] as Piece).box(Vector3(0.04, 0.95, 0.04), Vector3(x, 0.475, -0.22), WOOD)
		(out[2] as Piece).box(Vector3(0.04, 0.46, 0.04), Vector3(x, 0.23, 0.2), WOOD)
	return out


## Café table under a parasol.
static func _table(color: Color) -> Array:
	var out := _some(4)
	(out[0] as Piece).rod(0.5, 0.05, Vector3(0, 0.74, 0), WHITE, Basis.IDENTITY, 10)
	(out[1] as Piece).rod(0.28, 0.05, Vector3(0, 0.03, 0), DARK)
	(out[1] as Piece).rod(0.04, 0.72, Vector3(0, 0.37, 0), DARK, Basis.IDENTITY, 6)
	(out[2] as Piece).rod(0.03, 1.6, Vector3(0, 1.5, 0), WHITE, Basis.IDENTITY, 6)
	_canopy(out[3], Vector3(0, 2.2, 0), 1.15, 0.45, color)
	return out


static func _canopy(piece: Piece, top: Vector3, radius: float, drop: float, color: Color) -> void:
	for i in 8:
		var a := TAU * i / 8
		var b := TAU * (i + 1) / 8
		var p := top + Vector3(cos(a) * radius, -drop, sin(a) * radius)
		var q := top + Vector3(cos(b) * radius, -drop, sin(b) * radius)
		var n := Vector3(cos((a + b) * 0.5) * drop, radius, sin((a + b) * 0.5) * drop).normalized()
		var c := color if i % 2 == 0 else WHITE
		piece.tri(top, p, q, n, c)
		piece.tri(top, p, q, -n, c.darkened(0.3))


## Market stall: counter, striped awning and boxes of fruit.
static func _stall(color: Color) -> Array:
	var out := _some(8)
	(out[0] as Piece).box(Vector3(2.3, 0.8, 0.06), Vector3(0, 0.42, 0.55), color)
	(out[0] as Piece).box(Vector3(2.3, 0.1, 0.07), Vector3(0, 0.6, 0.56), WHITE)
	(out[1] as Piece).box(Vector3(2.4, 0.07, 1.1), Vector3(0, 0.86, 0.1), WOOD)
	for s in 2:
		var x := -1.12 if s == 0 else 1.12
		(out[2 + s] as Piece).box(Vector3(0.07, 2.0, 0.07), Vector3(x, 1.0, 0.6), WHITE)
		(out[2 + s] as Piece).box(Vector3(0.07, 2.35, 0.07), Vector3(x, 1.17, -0.5), WHITE)
	var slope := Basis(Vector3.RIGHT, 0.27)
	for i in 8:
		var c := color if i % 2 == 0 else WHITE
		var half: Piece = out[4 if i < 4 else 5]
		half.box(Vector3(0.32, 0.05, 1.5), Vector3((i - 3.5) * 0.32, 2.2, 0.1), c, slope)
		half.box(Vector3(0.32, 0.22, 0.04), Vector3((i - 3.5) * 0.32, 1.9, 0.83), c)
	var fruit := [ORANGE, LEAF, YELLOW, RED]
	for i in 4:
		var tray: Piece = out[6 if i < 2 else 7]
		var x := (i - 1.5) * 0.55
		tray.box(Vector3(0.5, 0.14, 0.7), Vector3(x, 0.97, 0.15), WOOD_DARK)
		for k in 6:
			tray.rod(0.09, 0.13, Vector3(x - 0.13 + (k % 2) * 0.26, 1.09, -0.07 + (k / 2) * 0.22), fruit[i], Basis.IDENTITY, 6, 0.04)
	return out


static func _stop_sign() -> Array:
	var out := _some(2)
	(out[0] as Piece).rod(0.04, 2.1, Vector3(0, 1.05, 0), STEEL, Basis.IDENTITY, 6)
	var flat := Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, PI / 8.0)
	(out[1] as Piece).rod(0.46, 0.03, Vector3(0, 2.1, 0.05), WHITE, flat, 8)
	(out[1] as Piece).rod(0.41, 0.03, Vector3(0, 2.1, 0.065), RED, flat, 8)
	(out[1] as Piece).text("STOP", Vector3(0, 2.1, 0.085), 0.24, WHITE)
	return out


## Car park barrier: a cabinet with a red and white arm lowered towards `way` (-1 = left).
static func _gate(way: float) -> Array:
	var out := _some(6)
	var box: Piece = out[0]
	box.box(Vector3(0.5, 0.1, 0.55), Vector3(0, 0.05, 0), DARK)
	box.box(Vector3(0.38, 1.05, 0.42), Vector3(0, 0.6, 0), WHITE)
	box.box(Vector3(0.4, 0.14, 0.44), Vector3(0, 0.98, 0), RED)
	box.box(Vector3(0.28, 0.34, 0.02), Vector3(0, 0.68, 0.215), BLUE)
	box.text("P", Vector3(0, 0.68, 0.23), 0.24, WHITE)
	(out[1] as Piece).rod(0.08, 0.14, Vector3(0, 1.2, 0), ORANGE)
	# Three lengths of arm, so it snaps.
	var stripe := GATE_ARM / 9.0
	for k in 9:
		(out[2 + k / 3] as Piece).box(Vector3(stripe, 0.16, 0.06), Vector3(way * (0.19 + (k + 0.5) * stripe), 0.95, 0.27), RED if k % 2 == 0 else WHITE)
	(out[2] as Piece).box(Vector3(0.3, 0.24, 0.05), Vector3(0, 0.95, 0.25), DARK)
	# The post its end rests on.
	var post := way * (GATE_ARM - 0.1)
	(out[5] as Piece).box(Vector3(0.08, 0.84, 0.08), Vector3(post, 0.42, 0.27), STEEL)
	(out[5] as Piece).box(Vector3(0.24, 0.05, 0.24), Vector3(post, 0.025, 0.27), DARK)
	return out


## "Entry is forbidden" in Russian under a no-entry disc.
static func _no_entry() -> Array:
	var out := _some(4)
	for s in 2:
		(out[s] as Piece).rod(0.05, 1.9, Vector3(-1.1 if s == 0 else 1.1, 0.95, -0.05), STEEL, Basis.IDENTITY, 6)
	var board: Piece = out[2]
	board.box(Vector3(3.3, 1.5, 0.05), Vector3(0, 1.45, 0.0), RED)
	board.box(Vector3(3.18, 1.38, 0.05), Vector3(0, 1.45, 0.01), WHITE)
	board.russian("ВЪЕЗД", Vector3(0, 1.8, 0.04), 0.44, RED)
	board.russian("ЗАПРЕЩЁН", Vector3(0, 1.08, 0.04), 0.44, RED)
	var flat := Basis(Vector3.RIGHT, PI * 0.5)
	var disc: Piece = out[3]
	disc.box(Vector3(0.08, 0.5, 0.04), Vector3(0, 2.3, -0.03), STEEL)
	disc.rod(0.46, 0.03, Vector3(0, 2.68, 0.0), WHITE, flat, 16)
	disc.rod(0.42, 0.03, Vector3(0, 2.68, 0.015), RED, flat, 16)
	disc.box(Vector3(0.6, 0.15, 0.03), Vector3(0, 2.68, 0.03), WHITE)
	return out


## Yellow board with black chevrons pointing the way the road turns.
static func _turn_sign(way: float) -> Array:
	var out := _some(3)
	for s in 2:
		(out[s] as Piece).rod(0.045, 1.5, Vector3(-0.6 if s == 0 else 0.6, 0.75, -0.04), STEEL, Basis.IDENTITY, 6)
	var board: Piece = out[2]
	board.box(Vector3(1.9, 0.85, 0.05), Vector3(0, 1.3, 0.02), BLACK)
	board.box(Vector3(1.82, 0.77, 0.05), Vector3(0, 1.3, 0.03), YELLOW)
	for i in 3:
		for half: float in [-1.0, 1.0]:
			board.box(Vector3(0.46, 0.15, 0.03), Vector3((i - 1) * 0.55, 1.3 + half * 0.15, 0.06), BLACK,
					Basis(Vector3.BACK, -half * way * 0.78))
	return out


static func _beach_chair(color: Color) -> Array:
	var out := _some(4)
	for k in 5:
		(out[0] as Piece).box(Vector3(0.62, 0.04, 0.25), Vector3(0, 0.34, 0.75 - k * 0.25), color if k % 2 == 0 else WHITE)
	var back := Basis(Vector3.RIGHT, 0.85)
	for k in 3:
		(out[1] as Piece).box(Vector3(0.62, 0.04, 0.25), Vector3(0, 0.34, -0.38) + back * Vector3(0, 0, -0.12 - k * 0.25), WHITE if k % 2 == 0 else color, back)
	for s in 2:
		var x := -0.34 if s == 0 else 0.34
		(out[2 + s] as Piece).box(Vector3(0.05, 0.06, 1.35), Vector3(x, 0.32, 0.22), WHITE)
		for z: float in [-0.35, 0.8]:
			(out[2 + s] as Piece).box(Vector3(0.05, 0.3, 0.05), Vector3(x, 0.15, z), WHITE)
	return out


static func _parasol(color: Color) -> Array:
	var out := _some(3)
	(out[0] as Piece).rod(0.04, 2.3, Vector3(0, 1.15, 0), WHITE, Basis.IDENTITY, 6)
	(out[1] as Piece).rod(0.3, 0.12, Vector3(0, 0.06, 0), DARK)
	_canopy(out[2], Vector3(0, 2.35, 0), 1.3, 0.5, color)
	return out


static func _tyre(piece: Piece, at: Vector3, band: Color) -> void:
	piece.rod(0.36, 0.1, at - Vector3.UP * 0.05, band, Basis.IDENTITY, 12)
	piece.rod(0.36, 0.1, at + Vector3.UP * 0.05, band, Basis.IDENTITY, 12, 0.31)
	piece.rod(0.17, 0.02, at + Vector3.UP * 0.1, DARK.lightened(0.15), Basis.IDENTITY, 8)


static func _tyres() -> Array:
	var out := _some(4)
	for i in 4:
		_tyre(out[i], Vector3(0.03 if i % 2 == 0 else -0.03, 0.11 + i * 0.21, 0), WHITE if i == 2 else BLACK)
	return out


## Pit crew's stand: canopy, tool chest, fuel can and a fresh set of tyres.
static func _pit_stand() -> Array:
	var out := _some(8)
	for s in 2:
		var x := -1.35 if s == 0 else 1.35
		for z: float in [-0.7, 0.7]:
			(out[s] as Piece).box(Vector3(0.07, 2.2, 0.07), Vector3(x, 1.1, z), STEEL)
	var roof: Piece = out[2]
	roof.box(Vector3(2.9, 0.06, 1.6), Vector3(0, 2.25, 0), RED)
	for i in 10:
		for row in 2:
			roof.box(Vector3(0.29, 0.14, 0.04), Vector3((i - 4.5) * 0.29, 2.17 - row * 0.14, 0.8), WHITE if (i + row) % 2 == 0 else BLACK)
	(out[3] as Piece).box(Vector3(1.0, 0.45, 0.05), Vector3(0, 1.75, 0.72), BLACK)
	(out[3] as Piece).text("PIT", Vector3(0, 1.75, 0.76), 0.3, YELLOW)
	var chest: Piece = out[4]
	chest.box(Vector3(0.8, 0.8, 0.45), Vector3(-0.75, 0.45, -0.3), RED)
	for k in 4:
		chest.box(Vector3(0.7, 0.03, 0.02), Vector3(-0.75, 0.2 + k * 0.18, -0.06), STEEL)
	(out[5] as Piece).rod(0.2, 0.6, Vector3(0.0, 0.3, -0.3), ORANGE)
	for i in 2:
		for k in 2:
			_tyre(out[6 + i], Vector3(0.65 + k * 0.02, 0.11 + (i * 2 + k) * 0.21, -0.2), BLACK)
	return out


## The ramp truck (game units, back end at z = 0, nose at -RAMP_LENGTH): a cab-over car
## transporter with its deck down. Nothing in the game has a maker's badge, nor does this.
static func truck(paint: Color) -> ArrayMesh:
	var p := Piece.new()
	var w := RAMP_WIDTH
	var l := RAMP_LENGTH
	var h := RAMP_HEIGHT
	var slope := Basis(Vector3.RIGHT, atan2(h, l))
	# Deck: a thin sloping slab with yellow edges and arrows pointing up it.
	p.slab(PackedVector2Array([Vector2(0, 0), Vector2(-l, h), Vector2(-l, h - 0.13), Vector2(-0.5, 0)]), w - 0.2, 0, DARK.lightened(0.12))
	for side: float in [-1.0, 1.0]:
		p.slab(PackedVector2Array([Vector2(0, 0.0), Vector2(-l, h + 0.005), Vector2(-l, h - 0.2), Vector2(-0.7, 0)]), 0.1, side * (w * 0.5 - 0.05), YELLOW)
	for i in 5:
		var z := -0.9 - i * 1.25
		for side: float in [-1.0, 1.0]:
			p.box(Vector3(0.72, 0.012, 0.17), Vector3(side * 0.26, -z * h / l + 0.004, z), YELLOW if i % 2 == 0 else WHITE,
					slope * Basis(Vector3.UP, -side * 0.7))
	# Chassis, props under the deck, rear lamps.
	for side: float in [-1.0, 1.0]:
		p.box(Vector3(0.1, 0.14, 4.4), Vector3(side * 0.4, 0.36, -4.4), DARK)
		for z: float in [-3.2, -4.4]:
			p.box(Vector3(0.09, -z * h / l - 0.3, 0.09), Vector3(side * 0.85, (-z * h / l + 0.25) * 0.5, z), STEEL)
		p.box(Vector3(0.25, 0.1, 0.05), Vector3(side * 0.8, 0.36, -2.25), RED)
		p.box(Vector3(0.05, 0.16, 1.7), Vector3(side * 0.95, 0.38, -4.3), STEEL)      # side guard
	p.box(Vector3(1.9, 0.1, 0.08), Vector3(0, 0.36, -2.3), DARK)
	# Cab: tall flat face, big windscreen, black slatted grille, deep bumper.
	var back := -5.45
	var front := -l + 0.06
	p.slab(PackedVector2Array([Vector2(back, 0.3), Vector2(back, 1.05), Vector2(front + 0.27, 1.32), Vector2(front + 0.08, 0.92),
			Vector2(front, 0.72), Vector2(front, 0.3)]), 1.9, 0, paint)
	var lean := Basis(Vector3.RIGHT, -atan2(0.19, 0.40))
	p.box(Vector3(1.7, 0.38, 0.03), Vector3(0, 1.11, front + 0.165), Color(0.09, 0.13, 0.18), lean)
	p.box(Vector3(1.5, 0.24, 0.03), Vector3(0, 0.79, front + 0.02), BLACK, Basis(Vector3.RIGHT, -0.2))
	for k in 3:
		p.box(Vector3(1.4, 0.025, 0.03), Vector3(0, 0.72 + k * 0.07, front + 0.0 + k * 0.02), STEEL)
	p.box(Vector3(1.96, 0.24, 0.12), Vector3(0, 0.34, front + 0.01), DARK)
	for side: float in [-1.0, 1.0]:
		p.box(Vector3(0.34, 0.11, 0.05), Vector3(side * 0.74, 0.55, front - 0.01), Color(0.95, 0.95, 0.85))
		p.box(Vector3(0.1, 0.11, 0.05), Vector3(side * 0.51, 0.55, front - 0.01), ORANGE)
		p.box(Vector3(0.02, 0.28, 0.6), Vector3(side * 0.955, 0.92, back - 0.72), Color(0.09, 0.13, 0.18))
		p.box(Vector3(0.02, 0.03, 0.14), Vector3(side * 0.96, 0.72, back - 0.38), STEEL)
		p.box(Vector3(0.12, 0.3, 0.06), Vector3(side * 1.06, 1.0, front + 0.3), BLACK)
		p.box(Vector3(0.04, 0.24, 0.5), Vector3(side * 0.95, 0.28, back - 0.3), DARK)
	# Orange beacons either side of the top of the ramp.
	for side: float in [-1.0, 1.0]:
		p.rod(0.05, 0.1, Vector3(side * (w * 0.5 - 0.05), h + 0.04, -l + 0.1), ORANGE, Basis.IDENTITY, 6)
	return p.mesh(Vector3.ZERO, 1.0)


## One pair of the truck's wheels, turning about the X axis.
static func truck_axle() -> ArrayMesh:
	var p := Piece.new()
	var across := Basis(Vector3.BACK, PI * 0.5)
	for side: float in [-1.0, 1.0]:
		p.rod(TRUCK_WHEEL, 0.26, Vector3(side * 0.88, 0, 0), BLACK, across, 12)
		p.rod(0.15, 0.03, Vector3(side * 1.02, 0, 0), STEEL, across, 8)
		for k in 4:
			var turn := Basis(Vector3.RIGHT, k * PI * 0.5)
			p.box(Vector3(0.02, 0.06, 0.06), Vector3(side * 1.035, 0, 0) + turn * Vector3(0, 0.09, 0), DARK, turn)
	return p.mesh(Vector3.ZERO, 1.0)


## Solid wedge under the whole deck. The back edge reaches below the road so nothing catches on it.
static func truck_shape() -> ConvexPolygonShape3D:
	var out := ConvexPolygonShape3D.new()
	var x := RAMP_WIDTH * 0.5
	var points := PackedVector3Array()
	for side: float in [-x, x]:
		points.append_array([Vector3(side, 0.0, 0.0), Vector3(side, RAMP_HEIGHT, -RAMP_LENGTH),
				Vector3(side, -0.2, -RAMP_LENGTH), Vector3(side, -0.2, 0.0)])
	out.points = points
	return out
