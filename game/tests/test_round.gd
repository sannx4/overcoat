extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var round_state: Node = main.get_node("RoundState")
	round_state.set_physics_process(false)
	var results: Array[Dictionary] = []
	var timer: Array[int] = []
	var health: Array[int] = []
	round_state.result_event.connect(func(r): results.append(r))
	round_state.timer_changed.connect(func(s): timer.append(s))
	round_state.health_changed.connect(func(h, _m): health.append(h))
	var failures := 0
	round_state.apply_impact({"id":1,"kind":"TARGET","region":"TORSO","profile_id":"long_glass"})
	round_state.apply_impact({"id":1,"kind":"TARGET","region":"HEAD","profile_id":"long_glass"})
	round_state.apply_impact({"id":2,"kind":"MISS","profile_id":"long_glass"})
	round_state.apply_impact({"id":3,"kind":"TARGET","region":"LIMB","profile_id":"long_glass"})
	if round_state.health != 15 or results.size() != 3 or health != [45,15] or results[1].damage != 0:
		failures += 1
	round_state.reset()
	round_state.apply_impact({"id":4,"kind":"TARGET","region":"HEAD","profile_id":"long_glass"})
	round_state.apply_impact({"id":5,"kind":"TARGET","region":"HEAD","profile_id":"long_glass"})
	if round_state.health != 0 or round_state.status != "COMPLETE" or results.size() != 4:
		failures += 1
	round_state.reset()
	timer.clear()
	round_state.step_clock(.2)
	round_state.step_clock(.9)
	round_state.step_clock(.1)
	if timer != [59]:
		failures += 1
	round_state.step_clock(100)
	if round_state.seconds_left != 0 or round_state.status != "TIME UP":
		failures += 1
	round_state.reset()
	round_state.apply_impact({"id":6,"kind":"TARGET","region":"LIMB","profile_id":"invalid"})
	if round_state.health != 100:
		failures += 1
	print("Damage resources, deduplication, reset, timeout: ", failures, " failures")
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
