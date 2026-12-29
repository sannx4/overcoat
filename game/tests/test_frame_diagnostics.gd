extends SceneTree
const Framing = preload("res://scripts/FrameDiagnostics.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene := load("res://scenes/Main.tscn").instantiate() as Node3D
	root.add_child(scene)
	var player := scene.get_node("Player") as CharacterBody3D
	var rig := player.get_node("CameraRig")
	var initial := Framing.snapshot(player, rig)
	rig.look_delta(Vector2(100, -85))
	var looked := Framing.snapshot(player, rig)
	var failures := 0
	if looked.body_yaw != initial.body_yaw or looked.body_pitch != initial.body_pitch:
		failures += 1
	if is_equal_approx(looked.view_yaw, initial.view_yaw) or is_equal_approx(looked.view_pitch, initial.view_pitch):
		failures += 1
	if Framing.diagram(looked).camera.is_equal_approx(Framing.diagram(looked).body):
		failures += 1
	rig.bank = 0.06
	rig.apply_visual()
	var banked := Framing.snapshot(player, rig)
	if not banked.aim.is_equal_approx(looked.aim) or not is_equal_approx(banked.visual_bank, 0.06):
		failures += 1
	scene.get_node("Overlay/GestureHUD").show_frame_diagnostics = true
	await process_frame
	await process_frame
	print("Frame diagnostics: %d failures" % failures)
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
