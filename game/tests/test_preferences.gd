extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var path := "user://overcoat-prefs-test.cfg"
	DirAccess.remove_absolute(path)
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	main.get_node("Preferences").profile_path = path
	root.add_child(main)
	var p: Node = main.get_node("Preferences")
	var rig: Node3D = main.get_node("Player/CameraRig")
	var model: Node3D = rig.get_node("Pitch/Camera3D/ViewModelRoot")
	var fail := 0
	p.equip("headgear","felt_hat")
	if p.equip("coat","invalid") or p.kit.coat != "none":
		print("FAIL at ",get_stack()[0].line); fail += 1
	p.hand = 1
	p.calibrate(50,350,.005)
	model.step_animation(1.0)
	if model.position.x >= 0 or model.model.scale.x != -1 or rig.preferred_hand != 1:
		print("FAIL at ",get_stack()[0].line); fail += 1
	if main.get_node("InputRouter").machine.dead_zone != 50 or rig.sensitivity != .005:
		print("FAIL at ",get_stack()[0].line); fail += 1
	main.queue_free()
	await process_frame
	main = load("res://scenes/Main.tscn").instantiate()
	main.get_node("Preferences").profile_path = path
	root.add_child(main)
	p = main.get_node("Preferences")
	if p.hand != 1 or p.kit.headgear != "felt_hat" or p.hold_ms != 350:
		print("FAIL at ",get_stack()[0].line); fail += 1
	p.haptics = true
	p.pulse()
	p.reset_calibration()
	if p.swipe != 24 or p.hold_ms != 200 or p.sensitivity != .0035:
		print("FAIL at ",get_stack()[0].line); fail += 1
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	print("Preferences (validation, mirror, persistence, reset, haptics): ",fail," failures")
	quit(1 if fail else 0)
