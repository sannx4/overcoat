extends SceneTree
## Run in graphical Godot (not --headless). Writes actual viewport images.
func _initialize() -> void:
	call_deferred("_run")

func _capture(path: String) -> bool:
	for i in range(5):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("No graphical viewport image.")
		return false
	return image.save_png(path) == OK

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Capture requires graphical Godot; omit --headless.")
		quit(1)
		return
	root.size = Vector2i(540, 960)
	DirAccess.make_dir_recursive_absolute("user://art020-captures")
	var studio := load("res://scenes/HeroPreview.tscn").instantiate() as Node3D
	root.add_child(studio)
	var ok := await _capture("user://art020-captures/hero_studio.png")
	root.remove_child(studio)
	studio.queue_free()
	var main := load("res://scenes/Main.tscn").instantiate() as Node3D
	root.add_child(main)
	var player := main.get_node("Player") as CharacterBody3D
	player.set_physics_process(false)
	player.global_position = Vector3(0, .861, -2.8)
	player.velocity = Vector3.ZERO
	var rig := player.get_node("CameraRig")
	var weapon := rig.get_node("Pitch/Camera3D/ViewModelRoot")
	main.get_node("RoundState").set_physics_process(false)
	main.get_node("Loadout").apply_index(2, false)
	rig.reset_look()
	weapon.reset()
	for i in range(40):
		weapon.step_animation(1.0/60)
	ok = (await _capture("user://art020-captures/arena_idle.png")) and ok
	rig.set_aiming(true)
	for i in range(60):
		await process_frame
	ok = (await _capture("user://art020-captures/arena_aim.png")) and ok
	print("Capture folder: ", ProjectSettings.globalize_path("user://art020-captures"))
	quit(0 if ok else 1)
