extends SceneTree
const Visuals = preload("res://scripts/GestureVisuals.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var p: CharacterBody3D = main.get_node("Player")
	var rig: Node3D = p.get_node("CameraRig")
	var hud: Control = main.get_node("Overlay/GestureHUD")
	for i in range(90):
		await physics_frame
	rig.look_delta(Vector2(210,0))
	p.queue_dash(Vector2(0,-180))
	await physics_frame
	await physics_frame
	var v: Vector3 = hud.movement_vector
	var flat := Vector3(p.velocity.x,0,p.velocity.z)
	var failures := int(v.length() <= 0 or not v.normalized().is_equal_approx(flat.normalized()))
	var projected := Visuals.screen_direction(v,rig.global_transform.basis)
	if not projected.is_equal_approx(Vector2.UP) or hud.movement_kind != "LEAP":
		failures += 1
	var previous: Vector3 = hud.movement_vector
	p.queue_dash(Vector2(1,1))
	await physics_frame
	if hud.movement_vector != previous:
		failures += 1
	print("Movement-guide actual accepted vector and yaw projection: ",failures," failures")
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
