extends Control
const Trace = preload("res://scripts/TouchTrace.gd")
func _draw() -> void:
	var font := ThemeDB.fallback_font
	var panel_width := size.x - 48
	var points := PackedVector2Array([Vector2(76, 80), Vector2(130, 108), Vector2(200, 100), Vector2(244, 64), Vector2(300, 45), Vector2(360, 65)])
	draw_rect(Rect2(Vector2.ZERO, size), Color("#202722"))
	draw_string(font, Vector2(24, 58), "TOUCH TRACE / CONTRAST", HORIZONTAL_ALIGNMENT_LEFT, panel_width, 24, Trace.LIGHT)
	for idx in range(2):
		var y := 108.0 + idx * 330.0
		var color := Color("#151b18") if idx == 0 else Color("#e5e1cf")
		var ink := Trace.LIGHT if idx == 0 else Trace.DARK
		draw_rect(Rect2(24, y, panel_width, 290), color)
		draw_string(font, Vector2(42, y + 38), "DARK SURFACE" if idx == 0 else "BRIGHT SURFACE", HORIZONTAL_ALIGNMENT_LEFT, panel_width - 36, 18, ink)
		var shifted := PackedVector2Array()
		for point in points:
			shifted.append(Vector2(point.x * panel_width / 492.0 + 24, point.y + y + 75))
		Trace.draw_on(self, shifted)
		draw_string(font, Vector2(42, y + 260), "2 px core / 4.5 px outline", HORIZONTAL_ALIGNMENT_LEFT, panel_width - 36, 17, ink)
