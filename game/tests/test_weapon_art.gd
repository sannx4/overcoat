extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var loadout: Node = main.get_node("Loadout")
	var rig: Node3D = main.get_node("Player/CameraRig")
	var weapon: Node3D = rig.get_node("Pitch/Camera3D/ViewModelRoot")
	rig.set_process(false)
	weapon.set_process(false)
	var failures := 0
	var counts: Array[int] = []
	for idx in range(3):
		rig.set_aiming(false)
		if not loadout.apply_index(idx, false): failures += 1
		var meshes: Array[Node] = weapon.model.find_children("*","MeshInstance3D",true,false)
		counts.append(meshes.size())
		if not weapon.model.scene_file_path.ends_with(["long_glass.glb", "iron_sight.glb", "brass_heavy.glb"][idx]): failures += 1
		if meshes.size() < 20 or not weapon.model.find_children("*","CollisionObject3D",true,false).is_empty():
			failures += 1
		for aiming: bool in [false, true]:
			rig.set_aiming(aiming)
			for i in range(45):
				weapon.step_animation(1.0/60)
			for part: MeshInstance3D in meshes:
				for j in range(8):
					if rig.camera.to_local(part.to_global(part.get_aabb().get_endpoint(j))).z >= -rig.camera.near:
						failures += 1
	if counts[0] == counts[1] and counts[1] == counts[2]: failures += 1
	print("Imported weapon models, hands, collision-free, idle/aim near plane: ", counts, " / ", failures, " failures")
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
