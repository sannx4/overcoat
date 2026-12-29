extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var rig: Node3D = main.get_node("Player/CameraRig")
	rig.set_process(false)
	var fails := 0
	rig.look_delta(Vector2(25, -12))
	var original_yaw: float = rig.yaw
	var original_pitch: float = rig.pitch
	var direction: Vector3 = rig.camera_relative_direction(Vector2.UP)
	for i in range(80):
		rig.dash_feedback(Vector3.RIGHT if i % 2 == 0 else Vector3.LEFT)
		rig.step_comfort(1.0 / 60)
		if absf(rig.bank) > deg_to_rad(rig.max_bank_degrees) + 0.0001 or rig.pulse > rig.max_fov_pulse + 0.0001:
			fails += 1
	if rig.yaw != original_yaw or rig.pitch != original_pitch or rig.camera_relative_direction(Vector2.UP).distance_to(direction) > 0.00001:
		fails += 1
	rig.landing_feedback()
	rig.step_comfort(0.05)
	if rig.settle >= 0.0 or rig.settle < -rig.max_landing_settle:
		fails += 1
	for i in range(120):
		rig.step_comfort(1.0 / 60.0)
	if absf(rig.bank) > 0.001 or absf(rig.pulse) > 0.001 or absf(rig.settle) > 0.001:
		fails += 1
	rig.dash_feedback(Vector3.RIGHT)
	rig.step_comfort(0.05)
	rig.set_reduced_motion(true)
	rig.dash_feedback(Vector3.LEFT)
	rig.landing_feedback()
	rig.step_comfort(0.05)
	if rig.bank != 0.0 or rig.pulse != 0.0 or rig.settle != 0.0 or rig.camera.rotation.z != 0.0 or rig.camera.fov != 64.0:
		fails += 1
	rig.reset_look()
	if rig.yaw != 0.0 or rig.pitch != 0.0:
		fails += 1
	print("Comfort: %d failures (80 alternating dashes, settling, reset, reduced motion)" % fails)
	main.queue_free()
	await process_frame
	quit(1 if fails else 0)
