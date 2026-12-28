extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var player: CharacterBody3D = main.get_node("Player")
	var rig: Node3D = player.get_node("CameraRig")
	var failures := 0
	rig.look_delta(Vector2(20000, -20000))
	if absf(rig.pitch - deg_to_rad(80.0)) > 0.001 or rig.yaw < -PI or rig.yaw >= PI:
		failures += 1
	rig.look_delta(Vector2(-31000, 40000))
	if absf(rig.pitch + deg_to_rad(80.0)) > 0.001 or rig.yaw < -PI or rig.yaw >= PI:
		failures += 1
	var direction: Vector3 = rig.camera_relative_direction(Vector2(1, 1))
	if absf(direction.y) > 0.001 or absf(direction.length() - 1.0) > 0.001 or player.rotation != Vector3.ZERO:
		failures += 1
	if not rig.has_node("Pitch/Camera3D/ViewModelRoot") or rig.camera_relative_direction(Vector2.ZERO) != Vector3.ZERO:
		failures += 1
	rig.reset_look()
	if rig.yaw != 0.0 or rig.pitch != 0.0 or rig.camera_relative_direction(Vector2.UP).distance_to(Vector3.FORWARD) > 0.001:
		failures += 1
	print("Camera: %d failures" % failures)
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
