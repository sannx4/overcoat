extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var player: CharacterBody3D = main.get_node("Player")
	var router: Node = main.get_node("InputRouter")
	var rig: Node3D = player.get_node("CameraRig")
	var failures := 0
	for i in range(90):
		await physics_frame
		if player.grounded:
			break
	if not player.grounded:
		failures += 1
	var m = router.machine
	m.press(3, Vector2(270, 700), 0)
	m.move(3, Vector2(270, 600), 10)
	await physics_frame
	await physics_frame
	if player.grounded:
		failures += 1
	var before: Vector3 = player.global_position
	m.advance(210)
	if not rig.aiming or m.state != "AIM":
		failures += 1
	for i in range(3):
		await physics_frame
	if player.grounded or player.global_position.distance_to(before) < 0.01:
		failures += 1
	m.cancel_zone_y = 864
	m.move(3, Vector2(270, 875), 230)
	m.release(3, Vector2(270, 875), 250)
	if rig.aiming or m.state != "CANCEL" or m.actions.any(func(a): return a.type == "SHOT"):
		failures += 1
	# Real recorder + state machine must release pointer ownership on zone cancel.
	router.reset_input()
	router.machine.cancel_zone_y = 864
	router.recorder.begin(7, Vector2(270, 730), 1000)
	router._publish()
	router.recorder.move(7, Vector2(270, 680), 1020)
	router._publish()
	router.machine.advance(1220)
	router.recorder.move(7, Vector2(270, 870), 1250)
	router._publish()
	if router.recorder.active_id != router.recorder.NO_POINTER or router.machine.active_id != router.machine.NONE or rig.aiming:
		failures += 1
	print("Focus + airborne physics + bottom cancel: %d failures" % failures)
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
