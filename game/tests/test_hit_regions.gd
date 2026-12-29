extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	await physics_frame
	var resolver: Node3D = main.get_node("ShotResolver")
	var target: Node3D = main.get_node("ClearTarget")
	var failures := 0
	var fixtures := [[Vector3(0,.53,2),Vector3.FORWARD,"HEAD"], [Vector3(0,0,-2),Vector3.BACK,"TORSO"], [Vector3(-2,.0,0),Vector3.RIGHT,"LIMB"], [Vector3(.255,0,2),Vector3.FORWARD,"TORSO"], [Vector3(0,.355,2),Vector3.FORWARD,"HEAD"]]
	for fixture in fixtures:
		var r: Dictionary = resolver.resolve({"id": 1, "origin": target.global_position + fixture[0], "direction": fixture[1], "profile_id": "long_glass"})
		if r.kind != "TARGET" or r.region != fixture[2]:
			print("Incorrect region: ", r, " expected ", fixture[2])
			failures += 1
	var impacts: Array[Dictionary] = []
	resolver.impact_resolved.connect(func(r): impacts.append(r))
	resolver.enqueue({"id": 2, "origin": target.global_position + Vector3(.255,0,2), "direction": Vector3.FORWARD})
	await physics_frame
	await physics_frame
	if impacts.size() != 1 or impacts[0].region != "TORSO":
		failures += 1
	print("Hit regions (front/back/side, coincident overlap, one impact): ", failures, " failures")
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
