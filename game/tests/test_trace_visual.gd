extends SceneTree
const Trace = preload("res://scripts/TouchTrace.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var failures := 0
	var points := Trace.points_from([{"position": Vector2(1, 2)}, {"position": Vector2(1, 2)}, {"position": Vector2(INF, 0)}, {}, {"position": Vector2(3, 4)}])
	if points != PackedVector2Array([Vector2(1, 2), Vector2(3, 4)]) or not Trace.points_from([]).is_empty():
		failures += 1
	if Trace.INNER_WIDTH >= Trace.OUTER_WIDTH:
		failures += 1
	var light := Trace.LIGHT.srgb_to_linear().get_luminance()
	var dark := Trace.DARK.srgb_to_linear().get_luminance()
	if (light + 0.05) / (dark + 0.05) < 7.0:
		failures += 1
	var scene := load("res://scenes/TraceContrast.tscn").instantiate() as Control
	root.add_child(scene)
	await process_frame
	await process_frame
	print("Trace visual: %d failures" % failures)
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
