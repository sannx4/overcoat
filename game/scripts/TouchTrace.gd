extends RefCounted
const DARK := Color("#101713")
const LIGHT := Color("#f4dfb0")
const OUTER_WIDTH := 4.5
const INNER_WIDTH := 2.0
const START_RADIUS := 3.5
const END_RADIUS := 4.5

static func points_from(samples: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for sample in samples:
		var point: Variant = sample.get("position", null)
		if not point is Vector2 or not point.is_finite():
			continue
		if points.is_empty() or not point.is_equal_approx(points[-1]):
			points.append(point)
	return points

static func draw_on(canvas: CanvasItem, points: PackedVector2Array, scale := 1.0) -> void:
	if points.is_empty():
		return
	if points.size() > 1:
		canvas.draw_polyline(points, DARK, OUTER_WIDTH * scale, true)
		canvas.draw_polyline(points, LIGHT, INNER_WIDTH * scale, true)
		canvas.draw_circle(points[0], (START_RADIUS + 1.2) * scale, DARK, true, -1.0, true)
		canvas.draw_circle(points[0], START_RADIUS * scale, LIGHT, true, -1.0, true)
	canvas.draw_circle(points[-1], (END_RADIUS + 1.2) * scale, DARK, true, -1.0, true)
	canvas.draw_circle(points[-1], END_RADIUS * scale, LIGHT, true, -1.0, true)
