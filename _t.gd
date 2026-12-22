extends Node3D
func _ready():
	for tn in TrackRegistry.tracks:
		var t = load(TrackRegistry.tracks[tn]).instantiate()
		preload("res://Race/solid_walls.gd").solidify(t)
		add_child(t)
		preload("res://Race/start_grid.gd").arrange(t)
		for i in 3: await get_tree().physics_frame
		var space := get_world_3d().direct_space_state
		var box := BoxShape3D.new(); box.size = Vector3(2.0, 1.0, 4.6)
		var s := tn + ":"
		var bad := 0
		var names := ["SpawnPoint"]
		for i in range(1, 8): names.append("AISpawnPoint%d" % i)
		for nm in names:
			var n: Node3D = t.get_node(nm)
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = box
			q.transform = Transform3D(n.global_basis, n.global_position + Vector3.UP * 0.9)
			var hits := space.intersect_shape(q, 4)
			var r := PhysicsRayQueryParameters3D.create(n.global_position + Vector3.UP * 2, n.global_position + Vector3.DOWN * 6)
			var g := space.intersect_ray(r)
			var gap: float = (n.global_position.y - g.position.y) if g else 99.0
			var hit_names := []
			for h in hits: hit_names.append(h.collider.name)
			if hits.size() > 0 or gap < -0.05 or gap > 1.5: bad += 1
			s += "\n   %s gap=%.2f hits=%s" % [nm, gap, hit_names]
		print(s if bad else tn + ": all 8 slots clear, on the ground")
		t.queue_free()
		await get_tree().physics_frame
	get_tree().quit()
