extends SceneTree
## Actual GPU viewport capture; never writes a fake screenshot in headless mode.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Visual capture requires a graphical Godot session (no --headless).")
		quit(2)
		return
	var args := OS.get_cmdline_user_args()
	var scene_path := "res://scenes/VisualBaseline.tscn"
	var output := "user://visual-baseline.png"
	if args.size() >= 1:
		output = args[0]
	if args.size() >= 2:
		scene_path = args[1]
	var packed := load(scene_path) as PackedScene
	if packed == null:
		printerr("Could not load capture scene: ", scene_path)
		quit(2)
		return
	# Rendering is kept at the reference portrait resolution, irrespective of
	# the usual editor/window override. No gameplay is running in this scene.
	root.size = Vector2i(540, 960)
	root.content_scale_size = Vector2i(540, 960)
	root.add_child(packed.instantiate())
	for index in range(5):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty() or image.get_size() != Vector2i(540, 960):
		printerr("Capture failed: expected a real 540x960 viewport.")
		quit(2)
		return
	if image.save_png(output) != OK:
		printerr("Cannot write ", output)
		quit(2)
		return
	print("Captured 540x960: ", ProjectSettings.globalize_path(output))
	quit()
