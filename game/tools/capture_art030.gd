extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func snap(label: String) -> bool:
	for _i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	return not image.is_empty() and image.save_png("user://art030/"+label+".png")==OK
func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Run with graphical Godot to capture actual gameplay.")
		quit(1)
		return
	root.size=Vector2i(540,960)
	DirAccess.make_dir_recursive_absolute("user://art030")
	var scene := load("res://scenes/Duel.tscn").instantiate() as Node3D
	root.add_child(scene)
	await process_frame
	await physics_frame
	var duel: Node = scene.get_node("DuelSession")
	var player: CharacterBody3D = scene.get_node("Player")
	var rig: Node3D = player.get_node("CameraRig")
	var ok := await snap("01_inspection")
	duel.start_round(true)
	player.set_physics_process(false)
	player.global_position=Vector3(0,.87,5.5)
	ok = (await snap("02_gameplay")) and ok
	player.global_position=Vector3(0,.87,-1.5)
	rig.reset_look()
	ok = (await snap("03_close_lane")) and ok
	player.global_position=Vector3(5,.87,1)
	rig.reset_look()
	rig.look_delta(Vector2(130,0))
	ok = (await snap("04_side_lane")) and ok
	print(ProjectSettings.globalize_path("user://art030"))
	quit(0 if ok else 1)
