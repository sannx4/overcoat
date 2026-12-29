extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene := load("res://scenes/VisualFraming.tscn").instantiate() as Node3D
	root.add_child(scene)
	await process_frame
	var reference := scene.get_node("Measurements")
	var failures := 0
	if not is_equal_approx(reference.capsule_height, 1.72) or not is_equal_approx(reference.eye_height, 1.48):
		failures += 1
	if reference.DOOR_HEIGHT <= reference.capsule_height or reference.DOOR_WIDTH <= reference.capsule_radius * 2.0:
		failures += 1
	for child in reference.get_children():
		if child is CollisionObject3D:
			failures += 1
	var camera := scene.get_node("Camera3D") as Camera3D
	for path in ["DoorLabel", "CapsuleLabel", "EyeLabel", "WidthLabel"]:
		var label := reference.get_node(path) as Label3D
		var point := camera.unproject_position(label.global_position)
		if not Rect2(Vector2(24, 32), Vector2(492, 888)).has_point(point) or camera.is_position_behind(label.global_position):
			failures += 1
	print("Framing visual: %d failures" % failures)
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
