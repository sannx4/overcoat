extends SceneTree
const Portrait = preload("res://scripts/PortraitLayout.gd")
func _initialize() -> void:
	var failures := 0
	var base := Portrait.calculate(Vector2(540, 960))
	if base.safe != Rect2(24, 32, 492, 888) or base.center != Vector2(270, 480):
		failures += 1
	for viewport: Vector2 in [Vector2(540, 960), Vector2(405, 720), Vector2(360, 640)]:
		var result := Portrait.calculate(viewport)
		if not result.safe.encloses(result.top) or not result.safe.encloses(result.bottom):
			failures += 1
		if not result.top.end.y < result.center.y or not result.bottom.position.y > result.center.y:
			failures += 1
	var insets := Portrait.calculate(Vector2(540, 960), Vector4(48, 70, 32, 64))
	if insets.safe != Rect2(48, 70, 460, 826):
		failures += 1
	print("Portrait visual: %d failures" % failures)
	quit(1 if failures else 0)
