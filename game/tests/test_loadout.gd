extends SceneTree
const TEST_PATH := "user://overcoat-loadout-test.cfg"
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	DirAccess.remove_absolute(TEST_PATH)
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	main.get_node("Loadout").profile_path = TEST_PATH
	root.add_child(main)
	await process_frame
	var loadout: Node = main.get_node("Loadout")
	var rig: Node3D = main.get_node("Player/CameraRig")
	var view: Node3D = rig.get_node("Pitch/Camera3D/ViewModelRoot")
	var router: Node = main.get_node("InputRouter")
	var state: Node = main.get_node("RoundState")
	var hud: Control = main.get_node("Overlay/GestureHUD")
	var failures := 0
	var point: Vector2 = hud.loadout_rect().get_center()
	for down in [true,false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.position = point
		event.pressed = down
		root.push_input(event,true)
	if loadout.selected_index != 1 or router.recorder.active_id != router.recorder.NO_POINTER or not router.recorder.samples.is_empty():
		failures += 1
	if router.shot_gate.cooldown_ms != 240 or view.active.profile_id != "iron_sight" or hud.loadout_name != "Iron Sight":
		failures += 1
	rig.set_aiming(true)
	if loadout.cycle():
		failures += 1
	for _i in range(60):
		rig.step_scope(1.0/60)
	if absf(rig.camera.fov - 48.0) > .02:
		failures += 1
	rig.set_aiming(false)
	if not loadout.cycle() or router.shot_gate.cooldown_ms != 650 or view.active.silhouette != 2:
		failures += 1
	state.apply_impact({"id":1,"kind":"TARGET","region":"TORSO","profile_id":"iron_sight"})
	state.apply_impact({"id":2,"kind":"TARGET","region":"LIMB","profile_id":"brass_heavy"})
	if state.health != 25:
		failures += 1
	# Switching must not shorten the recovery assigned to an already accepted shot.
	var gate = router.shot_gate
	gate.arm()
	if gate.release(1000,Vector3.ZERO,Vector3.FORWARD,"brass_heavy").is_empty():
		failures += 1
	gate.cooldown_ms = 240
	gate.arm()
	if not gate.release(1240,Vector3.ZERO,Vector3.FORWARD,"iron_sight").is_empty():
		failures += 1
	gate.arm()
	if gate.release(1650,Vector3.ZERO,Vector3.FORWARD,"iron_sight").is_empty():
		failures += 1
	gate.arm()
	if gate.release(1890,Vector3.ZERO,Vector3.FORWARD,"iron_sight").is_empty():
		failures += 1
	var config := ConfigFile.new()
	if config.load(TEST_PATH) != OK or config.get_value("loadout","selected_id") != "brass_heavy":
		failures += 1
	main.queue_free()
	await process_frame
	main = load("res://scenes/Main.tscn").instantiate()
	main.get_node("Loadout").profile_path = TEST_PATH
	root.add_child(main)
	if main.get_node("Loadout").selected_index != 2:
		failures += 1
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(TEST_PATH)
	print("Loadout (touch isolation, handling, damage snapshot, persisted reload): ", failures, " failures")
	quit(1 if failures else 0)
