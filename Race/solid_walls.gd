extends RefCounted
## Rebuilds a track's wall collision as solid blocks.
##
## The generated tracks (Tracks/gen_*/walls_shape.res) store their walls as a
## single triangle mesh: hollow 1.1 m boxes made of one-sided faces with no
## bottom. Once a car's corner got past a wall face (a spin, a hit, a turn
## against the wall) nothing pushed it back out, and the car was stuck inside
## the wall. Solid convex blocks always push a car out the short way.
##
## Each upward-facing top triangle of the wall mesh becomes a prism reaching
## from the wall top to below the road, so the result has the same footprint
## and height as the old walls.

const MIN_WALL_HEIGHT := 0.3   # top faces lower than this are ignored (kerbs, caps)
const BELOW_ROAD := 0.5        # how far the blocks reach below the lowest vertex
const HIGH := 8.0              # invisible wall above the walls, only for cars in the air ...
const HIGH_LAYER := 16         # ... which are the only ones that look at this layer (base_car.gd)


static func solidify(track: Node) -> void:
	for node in track.find_children("WallCollision", "CollisionShape3D", true, false):
		_solidify_shape(node as CollisionShape3D)


static func _solidify_shape(cs: CollisionShape3D) -> void:
	var mesh := cs.shape as ConcavePolygonShape3D
	if mesh == null:
		return
	var faces := mesh.get_faces()
	if faces.is_empty():
		return
	var min_y := INF
	for v in faces:
		min_y = minf(min_y, v.y)
	var bottom := min_y - BELOW_ROAD

	var body := cs.get_parent()
	var high := StaticBody3D.new()
	high.name = "HighWalls"
	high.collision_layer = HIGH_LAYER
	high.collision_mask = 0
	var made := 0
	for i in range(0, faces.size() - 2, 3):
		var a := faces[i]
		var b := faces[i + 1]
		var c := faces[i + 2]
		var n := (b - a).cross(c - a)
		if n.length_squared() < 1e-10:
			continue
		if absf(n.normalized().y) < 0.9:
			continue                                   # a side face, not a top
		if minf(a.y, minf(b.y, c.y)) - min_y < MIN_WALL_HEIGHT:
			continue                                   # floor-level face
		var block := ConvexPolygonShape3D.new()
		block.points = PackedVector3Array([
			a, b, c,
			Vector3(a.x, bottom, a.z), Vector3(b.x, bottom, b.z), Vector3(c.x, bottom, c.z),
		])
		var piece := CollisionShape3D.new()
		piece.name = "WallBlock%d" % made
		piece.shape = block
		piece.transform = cs.transform
		body.add_child(piece)
		var up := Vector3.UP * HIGH
		var upper := ConvexPolygonShape3D.new()
		upper.points = PackedVector3Array([a, b, c, a + up, b + up, c + up])
		var upper_piece := CollisionShape3D.new()
		upper_piece.shape = upper
		upper_piece.transform = cs.transform
		high.add_child(upper_piece)
		made += 1

	if made > 0:
		body.add_child(high)
		body.remove_child(cs)
		cs.queue_free()
	else:
		high.free()
		# Not the usual wall layout: at least make the faces solid from both sides.
		mesh.backface_collision = true
