extends SceneTree
var checks := 0
var failures := 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(description)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var old_ticks := Engine.physics_ticks_per_second
	var old_fps := Engine.max_fps
	var times: Array[float] = []
	var peaks: Array[float] = []
	for rate: int in [30,60,120]:
		Engine.physics_ticks_per_second = rate
		Engine.max_fps = rate
		var main: Node3D = load("res://scenes/Main.tscn").instantiate()
		root.add_child(main)
		var player: CharacterBody3D = main.get_node("Player")
		for i in range(rate):
			await physics_frame
		check(player.grounded, "Initial floor contact at %d Hz" % rate)
		var start: Vector3 = player.global_position
		player.queue_dash(Vector2(180,0))
		var lifted := false
		var peak := 0.0
		var airborne_ticks := 0
		for i in range(rate * 2):
			await physics_frame
			peak = maxf(peak, player.global_position.y - start.y)
			if not player.grounded:
				lifted = true
				airborne_ticks += 1
			elif lifted:
				break
		var duration := float(airborne_ticks)/rate
		var displacement := Vector2(player.global_position.x-start.x, player.global_position.z-start.z).length()
		times.append(duration)
		peaks.append(peak)
		check(lifted and player.grounded, "Vault returns to floor at %d Hz" % rate)
		check(peak > 0.40 and peak <= player.leap_height + 0.04, "Low, bounded height at %d Hz: %.3f" % [rate,peak])
		check(duration > 0.35 and duration < 0.65, "Bounded air time at %d Hz: %.3f" % [rate,duration])
		check(displacement > 2.0 and displacement <= player.max_dash_distance + 0.04, "Bounded horizontal travel at %d Hz" % rate)
		check(absf(player.global_position.y-start.y) < 0.035, "Consistent floor landing")
		print("Leap %d Hz: %.3f s, %.3f m peak, %.3f m travel" % [rate,duration,peak,displacement])
		main.queue_free()
		await process_frame
	check(times.max() - times.min() < 0.08, "Flight time stable across tick rates")
	check(peaks.max() - peaks.min() < 0.10, "Peak stable across tick rates")
	# Independently vary the render cap while leaving physics at 60 Hz.
	Engine.physics_ticks_per_second = 60
	var cap_times: Array[float] = []
	for cap: int in [30,60,120]:
		Engine.max_fps = cap
		var main: Node3D = load("res://scenes/Main.tscn").instantiate()
		root.add_child(main)
		var player: CharacterBody3D = main.get_node("Player")
		for i in range(60):
			await physics_frame
		player.queue_dash(Vector2(180,0))
		var lifted := false
		var ticks := 0
		for i in range(100):
			await physics_frame
			if not player.grounded:
				lifted = true
				ticks += 1
			elif lifted:
				break
		cap_times.append(ticks / 60.0)
		check(lifted and player.grounded and absf(player.global_position.y - 0.86) < 0.06, "Render cap %d FPS: stable landing at 60 Hz" % cap)
		print("Render cap %d FPS / fixed 60 Hz: %.3f s air time" % [cap,ticks/60.0])
		main.queue_free()
		await process_frame
	check(cap_times.max() - cap_times.min() <= 1.0/60.0, "Render caps do not change fixed-step trajectory")
	Engine.physics_ticks_per_second = old_ticks
	Engine.max_fps = old_fps
	print("Leap: %d/%d checks passed" % [checks-failures,checks])
	quit(1 if failures else 0)
