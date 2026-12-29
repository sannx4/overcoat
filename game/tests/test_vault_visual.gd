extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var p: CharacterBody3D = main.get_node("Player")
	var rig: Node3D = p.get_node("CameraRig")
	rig.set_process(false)
	for i in range(90):
		await physics_frame
	p.queue_dash(Vector2(180,0))
	var failures := 0
	var peak := 0.0
	var aim: Vector3 = rig.aim_direction()
	for i in range(80):
		await physics_frame
		rig.step_comfort(1.0/60)
		peak = maxf(peak,p.vault_fraction())
		if p.air_sequence_active and absf(rad_to_deg(rig.bank)) > rig.air_bank_limit_degrees+.001:
			failures += 1
	if peak < .7 or p.vault_fraction() != 0.0 or not rig.aim_direction().is_equal_approx(aim):
		failures += 1
	print("Vault silhouette elevation, level-bank cap and unchanged aim: ",failures," failures")
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
