extends Control
@onready var router: Node = get_node("../../InputRouter")
@onready var player: CharacterBody3D = get_node("../../Player")
var font: Font = ThemeDB.fallback_font
const INK := Color("#e5e1cf")
const GOLD := Color("#d4ad72")
const PANEL := Color(0.06, 0.08, 0.07, 0.88)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(router):
		return
	var w := size.x
	var h := size.y
	draw_rect(Rect2(16, 16, w - 32, 224), PANEL)
	draw_string(font, Vector2(32, 48), "OVERCOAT  /  MOVEMENT LAB", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, GOLD)
	var rec = router.recorder
	var pointer_text := "none" if rec.active_id == rec.NO_POINTER else str(rec.active_id)
	draw_string(font, Vector2(32, 78), "Pointer: %s   |   %s" % [pointer_text, "grounded" if player.grounded else "airborne"], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, INK)
	draw_string(font, Vector2(32, 109), "State: %s" % router.machine.state, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, INK)
	draw_string(font, Vector2(32, 140), "Air redirects: %d / %d  |  %s" % [player.air_redirects_remaining, player.max_air_redirects, player.last_move_result], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
	draw_string(font, Vector2(32, 169), "Wall kick: %d / 1  |  Total %d" % [player.wall_kicks_remaining, player.wall_kicks], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
	var flat_speed := Vector2(player.velocity.x, player.velocity.z).length()
	draw_string(font, Vector2(32, 198), "Speed %.1f m/s   •   Swipe / hold / aim" % flat_speed, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, INK)
	draw_line(Vector2(w / 2 - 9, h / 2), Vector2(w / 2 + 9, h / 2), GOLD, 2.0)
	draw_line(Vector2(w / 2, h / 2 - 9), Vector2(w / 2, h / 2 + 9), GOLD, 2.0)
	if not rec.samples.is_empty():
		var points := PackedVector2Array()
		for sample: Dictionary in rec.samples:
			points.append(sample.position)
		if points.size() > 1:
			draw_polyline(points, GOLD, 4.0, true)
		draw_circle(points[0], 6.0, INK)
		draw_circle(points[-1], 8.0, GOLD)
		var last: Dictionary = rec.samples.back()
		draw_rect(Rect2(16, h - 112, w - 32, 96), PANEL)
		draw_string(font, Vector2(32, h - 77), "%s   •   %d ms" % [router.machine.actions.back().type if not router.machine.actions.is_empty() else last.phase.to_upper(), last.time - rec.started_at], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, GOLD)
		draw_string(font, Vector2(32, h - 45), "Distance %.1f px   |   Samples %d" % [last.displacement.length(), rec.samples.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, INK)
