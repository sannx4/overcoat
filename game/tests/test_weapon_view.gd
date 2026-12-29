extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var rig: Node3D = main.get_node("Player/CameraRig")
	var weapon: Node3D = rig.get_node("Pitch/Camera3D/ViewModelRoot")
	var router: Node = main.get_node("InputRouter")
	weapon.set_process(false)
	rig.set_process(false)
	var failures := 0
	var aim: Vector3 = rig.aim_direction()
	router.shot_fired.emit({"id":1,"origin":rig.aim_origin(),"direction":aim,"profile_id":"long_glass"})
	router.shot_fired.emit({"id":1,"origin":rig.aim_origin(),"direction":aim,"profile_id":"long_glass"})
	if weapon.shots_animated != 1:
		failures += 1
	rig.set_aiming(true)
	for i in range(36):
		weapon.step_animation(1.0/60)
		for node: MeshInstance3D in weapon.find_children("*","MeshInstance3D",true,false):
			for j in range(8):
				var corner := node.get_aabb().get_endpoint(j)
				var camera_point: Vector3 = rig.camera.to_local(node.to_global(corner))
				if camera_point.z >= -rig.camera.near:
					failures += 1
	if not weapon.position.is_equal_approx(weapon.rest_position()) or weapon.rotation != Vector3.ZERO or not rig.aim_direction().is_equal_approx(aim):
		failures += 1
	if not weapon.find_children("*","CollisionObject3D",true,false).is_empty():
		failures += 1
	print("Weapon view (one animation, exact recovery, near-plane bounds, aim independence): ", failures, " failures")
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
