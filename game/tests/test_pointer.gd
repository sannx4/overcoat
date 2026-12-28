extends SceneTree
const Recorder = preload("res://scripts/PointerRecorder.gd")
func _initialize() -> void:
	var r := Recorder.new()
	var failures := 0
	if not r.begin(1, Vector2(10, 20), 100) or r.begin(2, Vector2.ZERO, 110):
		failures += 1
	if r.move(2, Vector2.ONE, 120) or r.end(2, Vector2.ONE, 130) or r.cancel(2, 140):
		failures += 1
	if not r.move(1, Vector2(40, 60), 150) or r.samples.back().displacement != Vector2(30, 40):
		failures += 1
	if not r.move(1, Vector2(50, 50), 130) or r.samples.back().time != 150:
		failures += 1
	if not r.cancel(1, 160) or r.end(1, Vector2.ZERO, 170) or r.active_id != r.NO_POINTER:
		failures += 1
	if not r.begin(r.MOUSE_POINTER, Vector2.ZERO, 200):
		failures += 1
	for i: int in range(300):
		r.move(r.MOUSE_POINTER, Vector2(i, i), 200 + i)
	if r.samples.size() != r.MAX_SAMPLES or not r.end(r.MOUSE_POINTER, Vector2.ONE, 510) or r.active_id != r.NO_POINTER:
		failures += 1
	print("Pointer: %d failures" % failures)
	quit(1 if failures else 0)
