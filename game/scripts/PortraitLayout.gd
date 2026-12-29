extends RefCounted
## Coordinates are in the logical canvas, not physical device pixels.
const REFERENCE := Vector2(540.0, 960.0)
const EDGE_X := 24.0
const EDGE_TOP := 32.0
const EDGE_BOTTOM := 40.0

static func calculate(viewport: Vector2, extra_insets := Vector4.ZERO) -> Dictionary:
	var scale := minf(viewport.x / REFERENCE.x, viewport.y / REFERENCE.y)
	var left := clampf(maxf(EDGE_X * scale, extra_insets.x), 0.0, viewport.x * 0.25)
	var top := clampf(maxf(EDGE_TOP * scale, extra_insets.y), 0.0, viewport.y * 0.20)
	var right := clampf(maxf(EDGE_X * scale, extra_insets.z), 0.0, viewport.x * 0.25)
	var bottom := clampf(maxf(EDGE_BOTTOM * scale, extra_insets.w), 0.0, viewport.y * 0.20)
	var safe := Rect2(left, top, viewport.x - left - right, viewport.y - top - bottom)
	var top_panel := Rect2(safe.position, Vector2(safe.size.x, 270.0 * scale))
	var bottom_panel := Rect2(Vector2(safe.position.x, safe.end.y - 82.0 * scale), Vector2(safe.size.x, 82.0 * scale))
	return {"safe": safe, "top": top_panel, "bottom": bottom_panel, "center": viewport * 0.5, "scale": scale}
