extends SceneTree
## Integration test: Godot event classes reach pointer recorder, machine and camera.
func _initialize() -> void:
	call_deferred("_run")

func touch(id: int, point: Vector2, pressed: bool, canceled: bool = false) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = point
	e.pressed = pressed
	e.canceled = canceled
	return e

func drag(id: int, point: Vector2) -> InputEventScreenDrag:
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = point
	return e

func mouse_button(point: Vector2, pressed: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = point
	e.pressed = pressed
	return e

func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var router: Node = main.get_node("InputRouter")
	var rig: Node3D = main.get_node("Player/CameraRig")
	var failures := 0
	root.push_input(touch(0, Vector2(100, 100), true), true)
	root.push_input(touch(1, Vector2(110, 110), true), true)
	root.push_input(drag(1, Vector2(300, 300)), true)
	root.push_input(drag(0, Vector2(150, 100)), true)
	if router.machine.state != "DASH" or router.recorder.active_id != 0 or router.recorder.samples.size() != 2:
		failures += 1
	router.machine.advance(router.machine.stable_since + router.machine.hold_ms)
	root.push_input(drag(0, Vector2(157, 100)), true)
	if router.machine.state != "AIM" or is_zero_approx(rig.yaw):
		failures += 1
	root.push_input(touch(0, Vector2(157, 100), false, true), true)
	if router.machine.state != "CANCEL" or router.machine.actions.back().type != "CANCEL":
		failures += 1
	for action: Dictionary in router.machine.actions:
		if action.type == "SHOT":
			failures += 1
	router.reset_input()
	root.push_input(mouse_button(Vector2(100, 100), true), true)
	var mouse := InputEventMouseMotion.new()
	mouse.position = Vector2(100, 40)
	root.push_input(mouse, true)
	root.push_input(mouse_button(Vector2(100, 40), false), true)
	if router.machine.state != "RELEASE" or router.machine.actions.size() != 1 or router.machine.actions[0].type != "DASH":
		failures += 1
	root.push_input(touch(0, Vector2(100, 100), true), true)
	root.push_input(drag(0, Vector2(100, 30)), true)
	router.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	if router.machine.state != "CANCEL" or router.recorder.active_id != router.recorder.NO_POINTER:
		failures += 1
	print("Router integration: %d failures" % failures)
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
