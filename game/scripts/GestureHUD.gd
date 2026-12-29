extends Control
const Portrait = preload("res://scripts/PortraitLayout.gd")
const Framing = preload("res://scripts/FrameDiagnostics.gd")
const TouchTrace = preload("res://scripts/TouchTrace.gd")
@export var show_frame_diagnostics := false
## Optional logical insets for devices with larger reserved edges (L,T,R,B).
@export var additional_safe_insets := Vector4.ZERO
@onready var router: Node = get_node("../../InputRouter")
@onready var player: CharacterBody3D = get_node("../../Player")
@onready var rig: Node3D = player.get_node("CameraRig")
@onready var resolver: Node3D = get_node("../../ShotResolver")
var font: Font = ThemeDB.fallback_font
const INK := Color("#e5e1cf")
const GOLD := Color("#d4ad72")
const PANEL := Color(0.06, 0.08, 0.07, 0.88)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V:
		show_frame_diagnostics = not show_frame_diagnostics

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(router):
		return
	var w := size.x
	var h := size.y
	var layout := Portrait.calculate(size, additional_safe_insets)
	var safe: Rect2 = layout.safe
	var top: Rect2 = layout.top
	var bottom: Rect2 = layout.bottom
	var scale: float = layout.scale
	var center: Vector2 = layout.center
	var text_x := top.position.x + 12 * scale
	var width := top.size.x - 24 * scale
	if rig.scope_mask_visible():
		draw_scope(center, minf(w,h) * 0.40)
	draw_rect(top, PANEL)
	draw_string(font, Vector2(text_x, top.position.y + 27 * scale), "OVERCOAT  /  FOCUS LAB", HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(23 * scale)), GOLD)
	var rec = router.recorder
	var pointer_text := "none" if rec.active_id == rec.NO_POINTER else str(rec.active_id)
	draw_string(font, Vector2(text_x, top.position.y + 55 * scale), "Pointer: %s   |   %s" % [pointer_text, "grounded" if player.grounded else "airborne"], HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(19 * scale)), INK)
	draw_string(font, Vector2(text_x, top.position.y + 82 * scale), "State: %s" % router.machine.state, HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(18 * scale)), INK)
	draw_string(font, Vector2(text_x, top.position.y + 109 * scale), "Air redirects: %d / %d  |  %s" % [player.air_redirects_remaining, player.max_air_redirects, player.last_move_result], HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(17 * scale)), GOLD)
	draw_string(font, Vector2(text_x, top.position.y + 136 * scale), "Wall kick: %d / 1  |  Total %d" % [player.wall_kicks_remaining, player.wall_kicks], HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(17 * scale)), GOLD)
	var flat_speed := Vector2(player.velocity.x, player.velocity.z).length()
	draw_string(font, Vector2(text_x, top.position.y + 163 * scale), "Speed %.1f m/s   •   Swipe / hold / aim" % flat_speed, HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(17 * scale)), INK)
	var profile: Resource = rig.profile()
	var name_text := str(profile.display_name) if profile != null else "Default"
	draw_string(font, Vector2(text_x, top.position.y + 190 * scale), "%s  |  FOV %.1f  |  %s" % [name_text, rig.camera.fov, "Low motion" if rig.reduced_motion else "Motion"], HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(16 * scale)), INK)
	draw_string(font, Vector2(text_x, top.position.y + 217 * scale), "Shots %d  |  %s" % [router.shot_gate.accepted, router.shot_gate.status], HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(16 * scale)), GOLD)
	var hit: Dictionary = resolver.last_result
	draw_string(font, Vector2(text_x, top.position.y + 244 * scale), "Impact: %s" % ("—" if hit.is_empty() else "%s  %.1f m" % [hit.kind, hit.distance]), HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(16 * scale)), INK)
	if show_frame_diagnostics and not rig.aiming:
		draw_frame_diagnostics(safe, top.end.y + 6 * scale, scale)
	if rig.aiming:
		var gap := 5.0
		for axis in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			draw_line(center + axis * gap, center + axis * 27, INK, 1.5, true)
		draw_circle(center, 2, GOLD)
		var zone_y: float = h * router.cancel_zone_ratio
		draw_rect(Rect2(0, zone_y, w, h - zone_y), Color(0.15, 0.045, 0.035, 0.91))
		var cancel_label_y := minf(zone_y + 32 * scale, safe.end.y - 4 * scale)
		if cancel_label_y < zone_y + 20 * scale:
			draw_rect(Rect2(safe.position.x, cancel_label_y - 23 * scale, safe.size.x, 29 * scale), PANEL)
		draw_string(font, Vector2(safe.position.x, cancel_label_y), "SLIDE DOWN TO CANCEL", HORIZONTAL_ALIGNMENT_CENTER, safe.size.x, maxi(10, roundi(18 * scale)), INK)
	else:
		draw_line(center - Vector2(9, 0), center + Vector2(9, 0), GOLD, 2.0)
		draw_line(center - Vector2(0, 9), center + Vector2(0, 9), GOLD, 2.0)
		var hint_x := safe.position.x + 28 * scale if rig.preferred_hand == 1 else safe.end.x - 28 * scale
		draw_circle(Vector2(hint_x, h * 0.76), 23, Color(0.7, 0.6, 0.4, 0.15), true)
		draw_arc(Vector2(hint_x, h * 0.76), 23, 0, TAU, 36, GOLD, 1.0, true)
	if not rec.samples.is_empty() and not rig.aiming:
		TouchTrace.draw_on(self, TouchTrace.points_from(rec.samples), scale)
		var last: Dictionary = rec.samples.back()
		draw_rect(bottom, PANEL)
		draw_string(font, Vector2(text_x, bottom.position.y + 30 * scale), "%s   •   %d ms" % [router.machine.actions.back().type if not router.machine.actions.is_empty() else last.phase.to_upper(), last.time - rec.started_at], HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(20 * scale)), GOLD)
		draw_string(font, Vector2(text_x, bottom.position.y + 59 * scale), "Distance %.1f px   |   Samples %d" % [last.displacement.length(), rec.samples.size()], HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(18 * scale)), INK)

func draw_scope(center: Vector2, radius: float) -> void:
	# Draw a circular opening on the SAME camera. A bounded ring of convex
	# polygons covers the viewport outside the opening, without a render pass.
	var outside := size.length() * 2.0
	for i in range(64):
		var a := TAU * float(i) / 64.0
		var b := TAU * float(i + 1) / 64.0
		var u := Vector2.from_angle(a)
		var v := Vector2.from_angle(b)
		draw_colored_polygon(PackedVector2Array([center + u * radius, center + u * outside, center + v * outside, center + v * radius]), Color(0.015, 0.02, 0.018, 0.96))
	draw_arc(center, radius - 1.0, 0, TAU, 96, GOLD, 2.0, true)

func draw_frame_diagnostics(safe: Rect2, panel_y: float, scale: float) -> void:
	var data := Framing.snapshot(player, rig)
	var directions := Framing.diagram(data)
	draw_rect(safe, Color(0.83, 0.68, 0.45, 0.5), false, 1.0, true)
	var panel := Rect2(Vector2(safe.position.x, panel_y), Vector2(safe.size.x, 100 * scale))
	draw_rect(panel, PANEL)
	var pivot := panel.position + Vector2(43, 51) * scale
	draw_circle(pivot, 26 * scale, Color(0.4, 0.5, 0.45, 0.18))
	draw_line(pivot, pivot + directions.body * 26 * scale, INK, 3 * scale, true)
	draw_line(pivot, pivot + directions.camera * 22 * scale, GOLD, 2 * scale, true)
	var label_x := panel.position.x + 82 * scale
	var label_width := panel.size.x - 90 * scale
	var font_size := maxi(10, roundi(16 * scale))
	draw_string(font, Vector2(label_x, panel_y + 24 * scale), "BODY  yaw %.0f°  pitch %.0f°" % [rad_to_deg(data.body_yaw), rad_to_deg(data.body_pitch)], HORIZONTAL_ALIGNMENT_LEFT, label_width, font_size, INK)
	draw_string(font, Vector2(label_x, panel_y + 49 * scale), "VIEW  yaw %.0f°  pitch %.0f°" % [rad_to_deg(data.view_yaw), rad_to_deg(data.view_pitch)], HORIZONTAL_ALIGNMENT_LEFT, label_width, font_size, GOLD)
	draw_string(font, Vector2(label_x, panel_y + 73 * scale), "Visual roll %.1f°  •  V to hide" % rad_to_deg(data.visual_bank), HORIZONTAL_ALIGNMENT_LEFT, label_width, font_size, INK)
