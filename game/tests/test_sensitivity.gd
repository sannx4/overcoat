extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var rig: Node3D = main.get_node("Player/CameraRig")
	var failures := 0
	rig.sensitivity = 0.004
	rig.scoped_sensitivity = 0.002
	rig.look_delta(Vector2(100, -50))
	if absf(rig.yaw + 0.4) > 0.0001 or absf(rig.pitch - 0.2) > 0.0001:
		failures += 1
	rig.reset_look()
	rig.set_aiming(true)
	rig.preferred_hand = 0
	rig.look_delta(Vector2(100, -50))
	var right := Vector2(rig.yaw, rig.pitch)
	rig.reset_look()
	rig.set_aiming(true)
	rig.preferred_hand = 1
	rig.look_delta(Vector2(100, -50))
	if Vector2(rig.yaw, rig.pitch).distance_to(right) > 0.00001 or right.distance_to(Vector2(-0.2, 0.1)) > 0.0001:
		failures += 1
	rig.look_delta(Vector2(3000, -3000))
	if absf(rig.pitch - deg_to_rad(80)) > 0.0001 or rig.yaw < -PI or rig.yaw >= PI:
		failures += 1
	rig.look_delta(Vector2(-300, 30))
	if rig.pitch >= deg_to_rad(80) or rig.camera_relative_direction(Vector2.UP).length() < 0.99:
		failures += 1
	print("Aim sensitivity + handedness + edge tracking: %d failures" % failures)
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
