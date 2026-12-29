extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	await physics_frame
	var failures := 0
	var target: Node3D = main.get_node("ClearTarget")
	var visual: Node3D = target.get_node("HeroVisual")
	var meshes := visual.find_children("*","MeshInstance3D",true,false)
	var skeletons := visual.find_children("*","Skeleton3D",true,false)
	var region_count := 0
	for child in target.get_children():
		if child is Area3D and child.is_in_group("practice_target"):
			region_count += 1
	if region_count != 6 or meshes.size() < 25 or skeletons.size() != 1:
		failures += 1
	if not visual.find_children("*","CollisionObject3D",true,false).is_empty() or absf(visual.global_position.y) > .005:
		failures += 1
	var resolver: Node3D = main.get_node("ShotResolver")
	var r: Dictionary = resolver.resolve({"id":1,"origin":Vector3(0,1.48,5.5),"direction":Vector3.FORWARD,"profile_id":"long_glass"})
	if r.kind != "TARGET" or r.region != "TORSO" or r.collider != "ClearTarget":
		failures += 1
	print("Hero GLB (",meshes.size()," imported mesh parts, ",skeletons.size()," skeleton, grounded, independent regions): ",failures," failures")
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
