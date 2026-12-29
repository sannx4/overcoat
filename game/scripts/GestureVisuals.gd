extends RefCounted
## Shape + text + luminance: no status requires distinguishing hues.
const FOCUS := Color("#e8d9aa")
const CANCEL := Color("#f4a391")
const MOVE := Color("#a7d4c7")
const NEUTRAL := Color("#e5e1cf")
static func descriptor(state: String) -> Dictionary:
	match state:
		"AIM", "HOLD": return {"shape":"ring", "label":"FOCUS", "color":FOCUS}
		"CANCEL": return {"shape":"cross", "label":"CANCELED", "color":CANCEL}
		"DASH": return {"shape":"arrow", "label":"MOVEMENT", "color":MOVE}
		_: return {"shape":"square", "label":state, "color":NEUTRAL}

static func draw_icon(canvas: CanvasItem, center: Vector2, radius: float, shape: String, color: Color) -> void:
	var stroke := maxf(1.0, radius * .23)
	match shape:
		"ring":
			canvas.draw_arc(center, radius, 0, TAU, 24, color, stroke, true)
			canvas.draw_circle(center, radius*.25, color)
		"cross":
			canvas.draw_line(center + Vector2(-1,-1)*radius, center + Vector2(1,1)*radius, color, stroke, true)
			canvas.draw_line(center + Vector2(1,-1)*radius, center + Vector2(-1,1)*radius, color, stroke, true)
		"arrow":
			canvas.draw_line(center + Vector2(-radius,0), center + Vector2(radius,0), color, stroke, true)
			canvas.draw_line(center + Vector2(radius*.1,-radius*.6), center + Vector2(radius,0), color, stroke, true)
			canvas.draw_line(center + Vector2(radius*.1,radius*.6), center + Vector2(radius,0), color, stroke, true)
		_:
			canvas.draw_rect(Rect2(center - Vector2.ONE*radius, Vector2.ONE*radius*2), color, false, stroke)
