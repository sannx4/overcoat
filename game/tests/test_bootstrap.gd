extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var errors: Array[String] = []
	var expected := Vector2i(540, 960)
	var actual := Vector2i(int(ProjectSettings.get_setting("display/window/size/viewport_width")), int(ProjectSettings.get_setting("display/window/size/viewport_height")))
	if actual != expected:
		errors.append("Portrait viewport mismatch.")
	if ProjectSettings.get_setting("display/window/stretch/aspect") != "keep":
		errors.append("Aspect must be preserved.")
	if root.content_scale_size != expected or root.content_scale_aspect != Window.CONTENT_SCALE_ASPECT_KEEP:
		errors.append("Root viewport does not preserve the virtual portrait canvas.")
	for test_size: Vector2i in [Vector2i(800, 600), Vector2i(360, 640)]:
		root.size = test_size
		await process_frame
		if root.get_visible_rect().size != Vector2(expected):
			errors.append("Portrait viewport changed after resize to " + str(test_size))
	if Engine.physics_ticks_per_second != 60:
		errors.append("Physics tick must be 60.")
	for action: String in ["debug_reset", "gesture_cancel", "look_left", "look_right", "look_up", "look_down"]:
		if not InputMap.has_action(action):
			errors.append("Missing input action: " + action)
	var boot := root.get_node_or_null("Bootstrap")
	if boot == null:
		errors.append("Bootstrap autoload missing.")
	else:
		await process_frame
		await physics_frame
		await process_frame
		if boot.render_frames <= 0 or boot.physics_ticks <= 0:
			errors.append("Independent frame/tick counters not progressing.")
	for message: String in errors:
		push_error(message)
	print("Bootstrap: %d failures" % errors.size())
	quit(1 if not errors.is_empty() else 0)
