extends SceneTree
func _initialize() -> void:
	call_deferred("_run")

func command(id: int, origin: Vector3, direction: Vector3) -> Dictionary:
	return {"id": id, "origin": origin, "direction": direction, "time_ms": 0, "profile_id": "long_glass"}

func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var resolver: Node3D = main.get_node("ShotResolver")
	var player: CharacterBody3D = main.get_node("Player")
	var view: Node3D = player.get_node("CameraRig/Pitch/Camera3D/ViewModelRoot")
	# A future collider in the view model deliberately uses the world layer.
	var excluded := StaticBody3D.new()
	excluded.collision_layer = 1
	excluded.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2, 2, 0.2)
	shape.shape = box
	excluded.add_child(shape)
	view.add_child(excluded)
	var failures := 0
	for i in range(90):
		await physics_frame
		if player.grounded:
			break
	# Wait another physics frame after registering all bodies.
	await physics_frame
	var clear: Dictionary = resolver.resolve(command(1, Vector3(0, 1.48, 5.5), Vector3.FORWARD))
	var blocked: Dictionary = resolver.resolve(command(2, Vector3(3, 1.48, 5.5), Vector3.FORWARD))
	var miss: Dictionary = resolver.resolve(command(3, Vector3(0, 3, 0), Vector3.UP))
	print("Clear: ", clear)
	print("Blocked: ", blocked)
	print("Miss: ", miss)
	if clear.kind != "TARGET" or clear.collider != "ClearTarget" or absf(clear.position.z + 5.91) > 0.03:
		failures += 1
	if blocked.kind != "WORLD" or blocked.collider != "CrateB" or absf(blocked.position.z + 7.0) > 0.03:
		failures += 1
	if miss.kind != "MISS" or miss.distance != resolver.max_distance:
		failures += 1
	var invalid: Dictionary = resolver.resolve(command(4, Vector3.ZERO, Vector3.ZERO))
	if invalid.kind != "INVALID":
		failures += 1
	var resolved: Array[Dictionary] = []
	resolver.impact_resolved.connect(func(r): resolved.append(r))
	resolver.enqueue(command(5, Vector3(0, 1.48, 5.5), Vector3.FORWARD))
	await physics_frame
	await physics_frame
	if resolved.size() != 1 or resolved[0].kind != "TARGET" or resolver.markers.size() != 1:
		failures += 1
	resolver.reset()
	if not resolver.last_result.is_empty() or not resolver.markers.is_empty() or not resolver.pending.is_empty():
		failures += 1
	# Routed gesture exercises the real signal-to-physics path.
	var router: Node = main.get_node("InputRouter")
	router.machine.press(1, Vector2(200, 400), 100)
	router.machine.move(1, Vector2(240, 400), 110)
	router.machine.advance(310)
	router.machine.release(1, Vector2(240, 400), 320)
	await physics_frame
	await physics_frame
	if resolved.size() != 2 or resolver.last_result.is_empty():
		failures += 1
	print("Raycast + exclusion + occlusion + routed impact: %d failures" % failures)
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
