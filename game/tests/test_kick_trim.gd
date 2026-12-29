extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var dressing: Node3D = main.get_node("PracticeDressing")
	var failures := 0
	var names: Array[String] = []
	for path in dressing.marked_kick_surfaces:
		var body := root.get_node(path)
		names.append(str(body.name))
		if not body.is_in_group("wall_kick"):
			failures += 1
	names.sort()
	if names != ["KickTrainingWall","LeftWall","RightWall"] or dressing.get_node("KickTrim").multimesh.instance_count != 6:
		failures += 1
	main.get_node("RightWall").remove_from_group("wall_kick")
	dressing.refresh_kick_trim()
	if dressing.get_node("KickTrim").multimesh.instance_count != 4 or dressing.marked_kick_surfaces.size() != 2:
		failures += 1
	if not dressing.find_children("*","CollisionObject3D",true,false).is_empty():
		failures += 1
	print("Kick trim (group-derived, removal refresh, visual-only geometry): ",failures," failures")
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
