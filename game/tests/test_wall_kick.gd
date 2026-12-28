extends SceneTree
const Solver = preload("res://scripts/WallKickSolver.gd")
var checks := 0
var failures := 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(description)

func _initialize() -> void:
	call_deferred("_run")

func add_wall(parent: Node3D, p: Vector3, size: Vector3, kick: bool) -> StaticBody3D:
	var wall := StaticBody3D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	wall.position = p
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	wall.add_child(collision)
	if kick:
		wall.add_to_group("wall_kick")
	parent.add_child(wall)
	return wall

func _run() -> void:
	var reflected := Solver.reflected_velocity(Vector3(-10,-1,-3),Vector3.RIGHT,0.82,13.0,2.0)
	check(reflected.x > 0 and reflected.z < 0 and reflected.y == 0 and reflected.length() < 13, "Reflection flips normal component, retains tangent and caps speed")
	check(Solver.reflected_velocity(Vector3(0,-10,0),Vector3.UP,0.82,13,2) == Vector3.ZERO, "Floor cannot kick")
	check(Solver.reflected_velocity(Vector3(0,10,0),Vector3.DOWN,0.82,13,2) == Vector3.ZERO, "Ceiling cannot kick")
	check(Solver.reflected_velocity(Vector3(10,0,-3),Vector3.RIGHT,0.82,13,2) == Vector3.ZERO, "Moving away cannot kick")
	check(Solver.reflected_velocity(Vector3(-0.5,0,-9),Vector3.RIGHT,0.82,13,2) == Vector3.ZERO, "Grazing contact cannot kick")
	check(Solver.blocked_corner(Vector3.RIGHT,[Vector3.RIGHT,Vector3.BACK]), "Nonparallel corner rejected")
	check(not Solver.blocked_corner(Vector3.RIGHT,[Vector3.RIGHT,Vector3.UP]), "Floor normal ignored in wall classification")
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var player: CharacterBody3D = main.get_node("Player")
	for i in range(90):
		await physics_frame
	check(player.grounded and player.wall_kicks == 0 and player.wall_kicks_remaining == 1, "Floor landing only restores, never kicks")
	player.queue_dash(Vector2(-180,0))
	for i in range(45):
		await physics_frame
		if player.wall_kicks == 1:
			break
	check(player.wall_kicks == 1 and not player.grounded, "Actual designated wall contact emits one airborne kick")
	check(player.velocity.x > 0 and player.wall_kicks_remaining == 0, "Physical reflection sends player away and spends kick")
	# Redirect back toward the contacted wall, with plenty of charge/flight time.
	player.queue_dash(Vector2(-180,0))
	for i in range(8):
		await physics_frame
	check(player.wall_kicks == 1, "Second contact in the same air sequence cannot kick")
	check(player.wall_kick_rejections > 0, "Repeated designated contact was actually rejected")
	check(player.global_position.x >= -3.8 + 0.175 + 0.32 - 0.04, "Capsule does not penetrate designated wall")
	for i in range(80):
		await physics_frame
	check(player.grounded and player.wall_kicks_remaining == 1, "Landing restores exactly one kick")
	player.reset_to_spawn()
	# Ordinary solid obstacle on the right; no wall_kick group.
	var ordinary := add_wall(main, Vector3(2.0,1.6,5.5),Vector3(0.25,3.2,4.0),false)
	for i in range(90):
		await physics_frame
	player.queue_dash(Vector2(180,0))
	for i in range(60):
		await physics_frame
	check(player.wall_kicks == 0 and player.global_position.x <= 2.0-0.125-0.32+0.04, "Ordinary static obstacle blocks but never kicks")
	ordinary.queue_free()
	player.reset_to_spawn()
	# Tight perpendicular corner; reflection heads into other wall.
	add_wall(main,Vector3(-1.8,1.6,5.5),Vector3(0.25,3.2,5.0),true)
	add_wall(main,Vector3(0,1.6,3.7),Vector3(5.0,3.2,0.25),false)
	for i in range(90):
		await physics_frame
	player.queue_dash(Vector2(-180,-180))
	for i in range(60):
		await physics_frame
	check(player.wall_kicks == 0, "Real blocked corner does not permit kick")
	check(player.wall_kick_rejections > 0, "Real corner candidate was rejected")
	print("Wall kick: %d/%d checks passed" % [checks-failures,checks])
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
