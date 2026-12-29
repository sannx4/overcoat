extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var rig: Node3D = main.get_node("Player/CameraRig")
	rig.set_process(false)
	var fail := 0
	rig.set_aiming(true)
	if not rig.scope_mask_visible() or rig.set_profile(1):
		fail += 1
	var prev: float = rig.camera.fov
	for i in range(60):
		rig.step_scope(1.0 / 60)
		if rig.camera.fov > prev + 0.00001 or rig.camera.fov < 36.0 - 0.00001 or absf(rig.camera.fov - prev) > 8.0:
			fail += 1
		prev = rig.camera.fov
	if absf(rig.camera.fov - 36.0) > 0.02:
		fail += 1
	rig.set_aiming(false)
	if rig.scope_mask_visible():
		fail += 1
	for i in range(60):
		rig.step_scope(1.0 / 60)
		if rig.camera.fov < prev - 0.00001 or rig.camera.fov > 64.0 + 0.00001:
			fail += 1
		prev = rig.camera.fov
	if absf(rig.camera.fov - 64.0) > 0.02 or not rig.set_profile(1):
		fail += 1
	rig.set_aiming(true)
	if rig.scope_mask_visible():
		fail += 1
	for i in range(60):
		rig.step_scope(1.0 / 60)
	if absf(rig.camera.fov - 48.0) > 0.02:
		fail += 1
	rig.reset_look()
	if rig.aiming or rig.camera.fov != 64.0:
		fail += 1
	var cameras := main.find_children("*", "Camera3D", true, false)
	if cameras.size() != 1:
		fail += 1
	print("Scope presets + FOV interpolation + single camera: %d failures" % fail)
	main.queue_free()
	await process_frame
	quit(1 if fail else 0)
