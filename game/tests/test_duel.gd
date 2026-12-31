extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene := load("res://scenes/Duel.tscn").instantiate() as Node3D
	root.add_child(scene)
	await process_frame
	for _i in range(4):
		await physics_frame
	var d: Node = scene.get_node("DuelSession")
	var player: CharacterBody3D = scene.get_node("Player")
	var state: Node = scene.get_node("RoundState")
	var router: Node = scene.get_node("InputRouter")
	var bot: CharacterBody3D = d.bot
	var fail := 0
	if d.phase != "INSPECTION" or d.nav.navigation_mesh.get_polygon_count() <= 0:
		fail += 1
	state.apply_impact({"id":1,"kind":"TARGET","region":"HEAD","profile_id":"long_glass"})
	if state.health != 100 or player.queue_dash(Vector2(0,-150)) or bot.try_shot(100):
		fail += 1
	d.run_command("headgear")
	if d.preview.get_node("CosmeticKit").get_child_count() != 2:
		fail += 1
	d.step(61)
	if d.phase != "ACTIVE" or player.global_position.distance_to(d.PLAYER_SPAWN) > .05 or bot.global_position.distance_to(d.RIVAL_SPAWN)>.05:
		fail += 1
	# Probe actual nav map and path around blocking crates.
	await physics_frame
	var map: RID = bot.navigator.get_navigation_map()
	var path := NavigationServer3D.map_get_path(map,Vector3(3,0,-10),Vector3(3,0,-5),true)
	if path.size() < 3:
		print("nav path ",path)
		fail += 1
	# Let physics advance the actual bot along a reachable nav route,
	# with the human too far away to trigger focus.
	player.global_position = Vector3(10,.87,12)
	bot.route_to(Vector3(0,0,-3))
	var reached := false
	for _i in range(140):
		await physics_frame
		if bot.global_position.distance_to(Vector3(0,0,-3)) < .9:
			reached = true
			break
	if not reached:
		print("Route arrival failure ",bot.global_position)
		fail += 1
	bot.set_physics_process(false)
	bot.gate.reset()
	bot.global_position = Vector3(0,0,-2)
	player.global_position = Vector3(0,.87,3)
	for _i in range(3):
		await physics_frame
	if not bot.visible_player() or not bot.try_shot(1000) or bot.try_shot(1001) or d.player_health >= 100:
		print("bot visibility/hit ",bot.visible_player()," ",d.player_health," ",bot.shots)
		fail += 1
	# CrateB between the actors blocks visibility and shooting.
	bot.global_position = Vector3(3,0,-10.5)
	player.global_position = Vector3(3,.87,-5.5)
	for _i in range(3):
		await physics_frame
	if bot.visible_player() or bot.try_shot(3000):
		fail += 1
	state.apply_impact({"id":2,"kind":"TARGET","region":"HEAD","profile_id":"long_glass"})
	if d.phase != "RESULT" or d.outcome != "DUEL WON" or bot.enabled or not router.shot_gate.armed == false:
		fail += 1
	var hp: int = d.player_health
	d.enemy_impact({"id":99,"kind":"TARGET","region":"HEAD","profile_id":"long_glass"})
	if hp != d.player_health:
		fail += 1
	d.begin_inspection()
	d.start_round(true)
	if d.phase != "ACTIVE" or bot.enabled or not d.practice or router.recorder.active_id != router.recorder.NO_POINTER:
		fail += 1
	scene.queue_free()
	await process_frame
	print("Offline duel (phase gating, preview, spawn, nav, legal hit, cooldown, occlusion, cleanup): ",fail," failures")
	quit(1 if fail else 0)
