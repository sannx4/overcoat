extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var player: CharacterBody3D = main.get_node("Player")
	var failures := 0
	for repetition: int in range(3):
		player.reset_to_spawn()
		for tick: int in range(90):
			await physics_frame
			if player.global_position.y < 0.78:
				failures += 1
				break
		if not player.is_on_floor() or absf(player.global_position.y - 0.86) > 0.06 or absf(player.velocity.y) > 0.05:
			failures += 1
			push_error("Unstable floor contact on repetition %d: y=%.3f vy=%.3f" % [repetition, player.global_position.y, player.velocity.y])
	print("Physics: %d failures, 3 drops, floor y=%.3f" % [failures, player.global_position.y])
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
