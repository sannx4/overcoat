extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var dressing: Node3D = main.get_node("PracticeDressing")
	var expected := {"PavingSeams": 26, "RailInlays": 2, "WallFrames": 14, "KickTrim": 2}
	var fail := 0
	for name in expected:
		var batch: Node = dressing.get_node_or_null(name)
		if not batch is MultiMeshInstance3D or batch.multimesh.instance_count != expected[name]:
			fail += 1
	if not dressing.find_children("*", "CollisionObject3D", true, false).is_empty() or dressing.get_child_count() != expected.size():
		fail += 1
	print("Visual dressing: %d failures; 44 deterministic visual-only instances in 4 batches" % fail)
	main.queue_free()
	await process_frame
	quit(1 if fail else 0)
