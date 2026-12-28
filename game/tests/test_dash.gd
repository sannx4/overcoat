extends SceneTree
const Solver = preload("res://scripts/DashSolver.gd")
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
	var basis := Basis.IDENTITY
	var solve := func(v: Vector2, b: Basis = Basis.IDENTITY) -> Vector3:
		return Solver.solve(v, b, 24.0, 180.0, 8.0, 13.0)
	check(solve.call(Vector2(23.99, 0)) == Vector3.ZERO, "Subthreshold input must not move")
	check(solve.call(Vector2.ZERO) == Vector3.ZERO, "Zero input")
	check(solve.call(Vector2(24, 0)).is_equal_approx(Vector3(8, 0, 0)), "Exact threshold")
	for pair in [[Vector2(0,-180),Vector3.FORWARD],[Vector2(0,180),Vector3.BACK],[Vector2(-180,0),Vector3.LEFT],[Vector2(180,0),Vector3.RIGHT]]:
		var result: Vector3 = solve.call(pair[0])
		check(result.normalized().is_equal_approx(pair[1]), "Screen cardinal maps to world direction")
		check(is_equal_approx(result.length(),13.0), "Cardinal max speed")
	var diagonal: Vector3 = solve.call(Vector2(180, -180))
	check(is_equal_approx(diagonal.length(),13.0) and is_equal_approx(absf(diagonal.x),absf(diagonal.z)), "Diagonal speed clamped and normalized")
	var rotated: Vector3 = solve.call(Vector2(0,-180), Basis(Vector3.UP, PI/2))
	check(rotated.normalized().is_equal_approx(Vector3.LEFT), "Yaw rotates movement")
	check(solve.call(Vector2(INF,0)) == Vector3.ZERO, "Non-finite swipe rejected")
	var combined := Solver.apply_impulse(Vector3(10,3,0), Vector3(13,0,0),0.25,13.0)
	check(combined.is_equal_approx(Vector3(13,3,0)), "Speed cap and vertical preservation")
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var player: CharacterBody3D = main.get_node("Player")
	var router: Node = main.get_node("InputRouter")
	for i in range(90):
		await physics_frame
	var start: Vector3 = player.global_position
	router.machine.press(1,Vector2(200,200),0)
	router.machine.move(1,Vector2(250,200),50)
	router.machine.release(1,Vector2(250,200),70)
	for i in range(10):
		await physics_frame
	check(player.global_position.x > start.x + 0.3 and absf(player.global_position.z-start.z) < 0.01, "Actual gesture routes to movement")
	check(player.accepted_dashes == 1, "One swipe produces one consumed dash")
	check(not player.queue_dash(Vector2(3,3)), "Player rejects small delta")
	for i in range(100):
		await physics_frame
	check(player.global_position.distance_to(start) <= player.max_dash_distance + 0.08, "Travel distance limit")
	check(player.is_on_floor(), "Returns to grounded state")
	print("Dash: %d/%d checks passed" % [checks-failures, checks])
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
