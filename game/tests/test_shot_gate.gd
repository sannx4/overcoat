extends SceneTree
const Gate = preload("res://scripts/ShotGate.gd")
func _initialize() -> void:
	call_deferred("_run")

func gesture(m, start: int, cancel := false) -> void:
	m.press(1, Vector2(200, 400), start)
	m.move(1, Vector2(240, 400), start + 10)
	m.advance(start + 210)
	if cancel:
		m.cancel(1, start + 220)
	else:
		m.release(1, Vector2(240, 400), start + 220)

func _run() -> void:
	var main: Node3D = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	var router: Node = main.get_node("InputRouter")
	var commands: Array[Dictionary] = []
	router.shot_fired.connect(func(c): commands.append(c))
	var m = router.machine
	var fails := 0
	m.press(1, Vector2(200, 400), 0)
	m.move(1, Vector2(240, 400), 10)
	m.release(1, Vector2(240, 400), 20)
	if commands.size() != 0:
		fails += 1
	gesture(m, 100)
	m.release(1, Vector2(240, 400), 350)
	router._on_action({"type": "SHOT", "time": 350})
	if commands.size() != 1 or commands[0].id != 1 or absf(commands[0].direction.length() - 1.0) > .00001:
		fails += 1
	gesture(m, 330) # release at 550; only 230 ms since the first shot.
	if commands.size() != 1 or router.shot_gate.rejected != 1:
		fails += 1
	gesture(m, 600, true)
	if commands.size() != 1:
		fails += 1
	gesture(m, 900)
	if commands.size() != 2 or commands[1].id != 2:
		fails += 1
	router.reset_input()
	gesture(m, 1300)
	if commands.size() != 3 or commands[2].id != 3:
		fails += 1
	var g := Gate.new()
	g.arm()
	if not g.release(100, Vector3.ZERO, Vector3.ZERO, "test").is_empty() or g.armed:
		fails += 1
	g.arm()
	if g.release(200, Vector3.ZERO, Vector3.FORWARD, "test").is_empty():
		fails += 1
	g.arm()
	if not g.release(199, Vector3.ZERO, Vector3.FORWARD, "test").is_empty():
		fails += 1
	print("Shot gate + router edge + reset IDs: %d failures" % fails)
	main.queue_free()
	await process_frame
	quit(1 if fails else 0)
