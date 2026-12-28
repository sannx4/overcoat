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
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var player: CharacterBody3D = main.get_node("Player")
	var router: Node = main.get_node("InputRouter")
	check(player.air_redirects_remaining == 0, "No charges granted before first floor contact")
	for i in range(90):
		await physics_frame
	check(player.grounded and player.air_redirects_remaining == 2, "Actual landing grants both charges")
	player.queue_dash(Vector2(180,0))
	await physics_frame
	await physics_frame
	check(not player.grounded and player.air_redirects_remaining == 2, "Launch does not consume charges")
	check(player.queue_dash(Vector2(0,-180)), "First rapid input enters queue")
	check(not player.queue_dash(Vector2(-180,0)), "Second input in same tick rejected")
	await physics_frame
	check(player.air_redirects_remaining == 2 and player.last_move_result == "COOLDOWN", "Cooldown cannot consume a charge")
	for i in range(7):
		await physics_frame
	var before_vy: float = player.velocity.y
	router.machine.press(1,Vector2(200,200),0)
	router.machine.move(1,Vector2(200,20),50)
	router.machine.release(1,Vector2(200,20),60)
	await physics_frame
	check(player.air_redirects_remaining == 1 and player.accepted_redirects == 1, "First actual midair swipe consumes one")
	check(player.velocity.z < -5.0 and absf(player.velocity.y - (before_vy-player.gravity/60.0)) < 0.10, "Redirect changes horizontal direction without resetting vertical arc")
	for i in range(6):
		await physics_frame
	player.queue_dash(Vector2(-180,0))
	await physics_frame
	check(player.air_redirects_remaining == 0 and player.accepted_redirects == 2, "Second redirect accepted")
	check(player.velocity.x < -5.0, "Second redirect changes direction")
	for i in range(6):
		await physics_frame
	check(not player.grounded, "Third input occurs before landing")
	player.queue_dash(Vector2(0,180))
	await physics_frame
	check(player.air_redirects_remaining == 0 and player.accepted_redirects == 2 and player.last_move_result == "NO_CHARGES", "Third redirect rejected before landing")
	for i in range(40):
		await physics_frame
	check(player.grounded and player.air_redirects_remaining == 2, "Confirmed landing restores charges")
	player.reset_to_spawn()
	check(player.air_redirects_remaining == 0 and not player.air_sequence_active, "Reset cancels old sequence, not fake landing")
	print("Redirect: %d/%d checks passed" % [checks-failures,checks])
	main.queue_free()
	await process_frame
	quit(1 if failures else 0)
