extends SceneTree
const Layout = preload("res://scripts/PortraitLayout.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var state: Node = main.get_node("RoundState")
	state.set_physics_process(false)
	var hud: Control = main.get_node("Overlay/GestureHUD")
	var failures := 0
	state.apply_impact({"id":1,"kind":"TARGET","region":"TORSO","profile_id":"long_glass"})
	state.apply_impact({"id":1,"kind":"TARGET","region":"TORSO","profile_id":"long_glass"})
	state.apply_impact({"id":2,"kind":"MISS"})
	state.step_clock(1.1)
	if hud.round_health != 45 or hud.round_result != "MISS" or hud.result_updates != 2 or hud.round_seconds != 59:
		failures += 1
	state.reset()
	if hud.round_health != 100 or hud.round_status != "ACTIVE" or hud.round_result != "":
		failures += 1
	for viewport in [Vector2(320, 568), Vector2(360, 800), Vector2(540, 960), Vector2(720, 1280)]:
		var layout: Dictionary = Layout.calculate(viewport, Vector4(20, 32, 20, 36))
		if not layout.safe.encloses(layout.top) or layout.top.end.y >= layout.center.y:
			failures += 1
	print("Round HUD (signal updates, duplicate prevention, safe portrait): ", failures, " failures")
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
