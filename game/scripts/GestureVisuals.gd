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

static func screen_direction(world_vector: Vector3, yaw_basis: Basis) -> Vector2:
	var local := yaw_basis.inverse() * world_vector
	var plane := Vector2(local.x, local.z)
	return plane.normalized() if plane.length_squared() > .0001 else Vector2.ZERO

static func draw_arrow(canvas: CanvasItem, center: Vector2, direction: Vector2, radius: float, color: Color) -> void:
	if direction.is_zero_approx():
		return
	var d := direction.normalized()
	var tip := center + d * radius
	var base := center - d * radius * .6
	var side := d.orthogonal() * radius * .33
	canvas.draw_line(base, tip, color, maxf(2.0,radius*.10), true)
	canvas.draw_line(tip, tip - d * radius*.48 + side, color, maxf(2.0,radius*.10), true)
	canvas.draw_line(tip, tip - d * radius*.48 - side, color, maxf(2.0,radius*.10), true)

static func pip_states(count: int, maximum: int) -> Array[bool]:
	var result: Array[bool] = []
	for i in range(clampi(maximum,0,4)):
		result.append(i < clampi(count,0,maximum))
	return result
