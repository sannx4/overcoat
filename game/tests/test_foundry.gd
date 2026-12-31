extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main := load("res://scenes/Main.tscn").instantiate() as Node3D
	root.add_child(main)
	await process_frame
	var art: Node3D = main.get_node("FoundryArt")
	var fail := 0
	if art.find_children("*","CollisionObject3D",true,false).size()!=0:
		fail+=1
	if art.get_node("Dressing_brick").multimesh.instance_count < 5 or art.get_node("Dressing_steel").multimesh.instance_count < 100:
		fail+=1
	if main.get_node("RearWall/CollisionShape3D").shape.size != Vector3(24,6,.4):
		fail+=1
	if main.get_node("Ground/Mesh").material_override.albedo_texture == null or not main.get_node("WorldEnvironment").environment.fog_enabled:
		fail+=1
	if art.get_node("Dressing_water").multimesh.instance_count != 4:
		fail+=1
	main.queue_free()
	await process_frame
	print("Foundry art (materials, visual-only, collision invariants, fog, water): ",fail," failures")
	quit(1 if fail else 0)
