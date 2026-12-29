extends SceneTree
const Machine = preload("res://scripts/GestureMachine.gd")
func _initialize() -> void:
	var fixtures: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/gestures.json"))
	var failures := 0
	for fixture: Dictionary in fixtures:
		var m := Machine.new()
		m.cancel_zone_y = float(fixture.get("cancel_zone_y", INF))
		for e: Array in fixture.events:
			var id := int(e[1])
			var p := Vector2(float(e[2]), float(e[3]))
			var t := int(e[4])
			match e[0]:
				"down": m.press(id, p, t)
				"move": m.move(id, p, t)
				"tick": m.advance(t)
				"up": m.release(id, p, t)
				"cancel": m.cancel(id, t)
		var actual: Array = []
		for action: Dictionary in m.actions:
			actual.append(action.type)
		if actual != fixture.expect or m.state != fixture.state or m.active_id != m.NONE:
			push_error("%s: %s / %s expected %s / %s" % [fixture.name, actual, m.state, fixture.expect, fixture.state])
			failures += 1
		else:
			print("PASS ", fixture.name)
	print("Gestures: %d/%d passed" % [fixtures.size() - failures, fixtures.size()])
	quit(1 if failures else 0)
