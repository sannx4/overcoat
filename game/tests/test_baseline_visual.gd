extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene := load("res://scenes/VisualBaseline.tscn").instantiate() as Node3D
	root.add_child(scene)
	await process_frame
	var floor_mesh := scene.get_node("Ground").mesh as BoxMesh
	var floor_material := floor_mesh.material as StandardMaterial3D
	var light := scene.get_node("KeyLight") as DirectionalLight3D
	var camera := scene.get_node("Camera3D") as Camera3D
	var failures := 0
	if not is_equal_approx(floor_material.albedo_color.r, floor_material.albedo_color.g) or not is_equal_approx(floor_material.albedo_color.g, floor_material.albedo_color.b):
		failures += 1
	if light.light_color != Color.WHITE or not light.shadow_enabled or not is_equal_approx(camera.position.y, 1.48):
		failures += 1
	if not camera.current or not is_equal_approx(camera.fov, 64.0):
		failures += 1
	print("Neutral baseline: %d failures" % failures)
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
