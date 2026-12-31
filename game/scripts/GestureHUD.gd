extends Control
const Portrait = preload("res://scripts/PortraitLayout.gd")
const Framing = preload("res://scripts/FrameDiagnostics.gd")
const Visuals = preload("res://scripts/GestureVisuals.gd")
const TouchTrace = preload("res://scripts/TouchTrace.gd")
@export var show_frame_diagnostics := false
## Optional logical insets for devices with larger reserved edges (L,T,R,B).
@export var additional_safe_insets := Vector4.ZERO
@onready var router: Node = get_node("../../InputRouter")
@onready var player: CharacterBody3D = get_node("../../Player")
@onready var rig: Node3D = player.get_node("CameraRig")
@onready var resolver: Node3D = get_node("../../ShotResolver")
@onready var round_state: Node = get_node("../../RoundState")
@onready var loadout: Node = get_node("../../Loadout")
var movement_vector := Vector3.ZERO
var movement_kind := ""
var movement_remaining := 0.0
var loadout_name := "Long Glass"
var round_health := 100
var round_maximum := 100
var round_seconds := 60
var round_status := "ACTIVE"
var round_result := ""
var result_updates := 0
var font: Font = ThemeDB.fallback_font
const INK := Color("#e5e1cf")
const GOLD := Color("#d4ad72")
const PANEL := Color(0.06, 0.08, 0.07, 0.88)

func _ready() -> void:
	# Read the initial snapshot once; subsequent round changes are signals.
	_on_health(round_state.health, round_state.max_health)
	_on_timer(round_state.seconds_left)
	_on_status(round_state.status)
	round_state.health_changed.connect(_on_health)
	round_state.timer_changed.connect(_on_timer)
	round_state.status_changed.connect(_on_status)
	round_state.result_event.connect(_on_result)
	_on_loadout(loadout.selected())
	loadout.selection_changed.connect(_on_loadout)
	player.movement_feedback.connect(_on_movement)
	Bootstrap.reset_requested.connect(_clear_movement)

func _on_movement(vector: Vector3, kind: String) -> void:
	movement_vector = vector
	movement_kind = kind
	movement_remaining = .65

func _clear_movement() -> void:
	movement_remaining = 0.0
	movement_vector = Vector3.ZERO

func _on_loadout(profile: Resource) -> void:
	loadout_name = str(profile.display_name)
	queue_redraw()

func loadout_rect() -> Rect2:
	var layout := Portrait.calculate(size, additional_safe_insets)
	var top: Rect2 = layout.top
	var scale: float = layout.scale
	var duel := get_node_or_null("../../DuelSession")
	if duel != null:
		top.size.y = 118 * scale
	var x := top.position.x + 12 * scale if rig.preferred_hand == 1 else top.end.x - 180 * scale
	return Rect2(Vector2(x, top.end.y - 46 * scale), Vector2(168, 42) * scale)

func loadout_hit(point: Vector2) -> bool:
	return not rig.aiming and loadout_rect().has_point(point)

func _on_health(current: int, maximum: int) -> void:
	round_health = current
	round_maximum = maximum
	queue_redraw()

func _on_timer(seconds: int) -> void:
	round_seconds = seconds
	queue_redraw()

func _on_status(status: String) -> void:
	round_status = status
	if status == "ACTIVE":
		round_result = ""
	queue_redraw()

func _on_result(result: Dictionary) -> void:
	result_updates += 1
	if result.damage > 0:
		round_result = "%s  −%d" % [result.region, result.damage]
	else:
		round_result = str(result.kind)
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V:
		show_frame_diagnostics = not show_frame_diagnostics

func _process(delta: float) -> void:
	movement_remaining = maxf(0.0, movement_remaining - delta)
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(router):
		return
	var duel := get_node_or_null("../../DuelSession")
	if duel != null and duel.phase != "ACTIVE":
		draw_session(duel)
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
	if duel != null:
		draw_duel_top(duel,top,scale)
	else:
		draw_rect(top, PANEL)
		draw_string(font, Vector2(text_x, top.position.y + 25 * scale), ("OFFLINE DUEL" if duel != null and not duel.practice else "PRACTICE ROUND"), HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(18 * scale)), GOLD)
		var timer_text := "%02d:%02d" % [round_seconds / 60, round_seconds % 60]
		draw_string(font, Vector2(text_x, top.position.y + 25 * scale), timer_text, HORIZONTAL_ALIGNMENT_RIGHT, width, maxi(10, roundi(20 * scale)), INK)
		var hp_rect := Rect2(Vector2(text_x, top.position.y + 38 * scale), Vector2(width, 13 * scale))
		draw_rect(hp_rect, Color("#353b35"))
		draw_rect(Rect2(hp_rect.position, Vector2(hp_rect.size.x * float(round_health) / maxf(1.0, round_maximum), hp_rect.size.y)), GOLD)
		draw_rect(hp_rect, INK, false, maxf(1.0, scale))
		draw_string(font, Vector2(text_x, top.position.y + 72 * scale), ("RIVAL %d / %d  ·  YOU %d" % [round_health,round_maximum,duel.player_health] if duel != null and not duel.practice else "TARGET %d / %d   |   %s" % [round_health, round_maximum, round_status]), HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(16 * scale)), INK)
		draw_string(font, Vector2(text_x, top.position.y + 99 * scale), round_result if not round_result.is_empty() else "Swipe • hold • release", HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(17 * scale)), GOLD)
		var gesture := Visuals.descriptor(router.machine.state)
		Visuals.draw_icon(self, Vector2(text_x + 9 * scale, top.position.y + 117 * scale), 8 * scale, gesture.shape, gesture.color)
		draw_string(font, Vector2(text_x + 24 * scale, top.position.y + 124 * scale), "%s  |  %s" % [gesture.label, player.last_move_result], HORIZONTAL_ALIGNMENT_LEFT, width - 24 * scale, maxi(10, roundi(16 * scale)), gesture.color)
		var pips := Visuals.pip_states(player.air_redirects_remaining, player.max_air_redirects)
		for i in range(pips.size()):
			var rect := Rect2(Vector2(text_x + i * 16 * scale, top.position.y + 136 * scale), Vector2(12,12)*scale)
			if pips[i]:
				draw_rect(rect, GOLD)
			else:
				draw_rect(rect, GOLD, false, maxf(1.0,scale))
			if not pips[i]:
				draw_line(rect.position,rect.end,INK,maxf(1.0,scale),true)
				draw_line(Vector2(rect.end.x,rect.position.y),Vector2(rect.position.x,rect.end.y),INK,maxf(1.0,scale),true)
		var pip_width := maxf(12.0, pips.size()*16.0) * scale
		draw_string(font, Vector2(text_x + pip_width + 5 * scale, top.position.y + 148 * scale), "AIR %d/%d · KICK %d/1" % [player.air_redirects_remaining, player.max_air_redirects, player.wall_kicks_remaining], HORIZONTAL_ALIGNMENT_LEFT, width - pip_width - 180 * scale, maxi(10, roundi(14 * scale)), GOLD)
		draw_string(font, Vector2(text_x + (180 * scale if rig.preferred_hand == 1 else 0.0), top.position.y + 174 * scale), "Shots %d | %s" % [router.shot_gate.accepted, router.shot_gate.status], HORIZONTAL_ALIGNMENT_LEFT, width - 176 * scale, maxi(10, roundi(14 * scale)), INK)
		var button := loadout_rect()
		draw_rect(button, Color("#33382e"))
		draw_rect(button, GOLD, false, maxf(1.0, scale))
		draw_string(font, button.position + Vector2(6, 27) * scale, "%s  ›" % loadout_name, HORIZONTAL_ALIGNMENT_CENTER, button.size.x - 12 * scale, maxi(10, roundi(15 * scale)), INK)
	var rec = router.recorder
	if show_frame_diagnostics and not rig.aiming:
		draw_frame_diagnostics(safe, top.end.y + 6 * scale, scale)
	if rig.aiming:
		var gap := 5.0
		for axis in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			draw_line(center + axis * gap, center + axis * 27, Visuals.FOCUS, 1.5, true)
		draw_circle(center, 2, Visuals.FOCUS)
		var zone_y: float = h * router.cancel_zone_ratio
		draw_rect(Rect2(0, zone_y, w, h - zone_y), Color(0.15, 0.045, 0.035, 0.91))
		var cancel_label_y := minf(zone_y + 32 * scale, safe.end.y - 4 * scale)
		if cancel_label_y < zone_y + 20 * scale:
			draw_rect(Rect2(safe.position.x, cancel_label_y - 23 * scale, safe.size.x, 29 * scale), PANEL)
		Visuals.draw_icon(self, Vector2(safe.position.x + 12 * scale, cancel_label_y - 7 * scale), 6 * scale, "cross", Visuals.CANCEL)
		draw_string(font, Vector2(safe.position.x + 25 * scale, cancel_label_y), "SLIDE DOWN TO CANCEL", HORIZONTAL_ALIGNMENT_CENTER, safe.size.x - 50 * scale, maxi(10, roundi(18 * scale)), Visuals.CANCEL)
	else:
		draw_line(center - Vector2(9, 0), center + Vector2(9, 0), GOLD, 2.0)
		draw_line(center - Vector2(0, 9), center + Vector2(0, 9), GOLD, 2.0)
		var hint_x := safe.position.x + 28 * scale if rig.preferred_hand == 1 else safe.end.x - 28 * scale
		draw_circle(Vector2(hint_x, h * 0.76), 23, Color(0.7, 0.6, 0.4, 0.15), true)
		draw_arc(Vector2(hint_x, h * 0.76), 23, 0, TAU, 36, GOLD, 1.0, true)
		if player.air_sequence_active:
			draw_vault(safe, scale)
		if movement_remaining > 0.0:
			var pivot := center + Vector2(0, 110 * scale)
			var direction := Visuals.screen_direction(movement_vector, rig.global_transform.basis)
			draw_circle(pivot, 29 * scale, PANEL)
			Visuals.draw_arrow(self, pivot, direction, 21 * scale, Visuals.MOVE)
			draw_string(font, pivot + Vector2(-75, 49) * scale, movement_kind, HORIZONTAL_ALIGNMENT_CENTER, 150 * scale, maxi(10, roundi(16 * scale)), Visuals.MOVE)
	if not rec.samples.is_empty() and not rig.aiming:
		if duel == null or rec.active_id != rec.NO_POINTER or show_frame_diagnostics:
			TouchTrace.draw_on(self, TouchTrace.points_from(rec.samples), scale)
		if duel == null or show_frame_diagnostics:
			var last: Dictionary = rec.samples.back()
			draw_rect(bottom, PANEL)
			draw_string(font, Vector2(text_x, bottom.position.y + 30 * scale), "%s   •   %d ms" % [router.machine.actions.back().type if not router.machine.actions.is_empty() else last.phase.to_upper(), last.time - rec.started_at], HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(20 * scale)), GOLD)
			draw_string(font, Vector2(text_x, bottom.position.y + 59 * scale), "Distance %.1f px   |   Samples %d" % [last.displacement.length(), rec.samples.size()], HORIZONTAL_ALIGNMENT_LEFT, width, maxi(10, roundi(18 * scale)), INK)

func draw_vault(safe: Rect2, scale: float) -> void:
	# Profile silhouette depicts low clearance and a measured elevation tick.
	var base := safe.position + Vector2(15 * scale, safe.size.y * .64)
	var points := PackedVector2Array()
	for i in range(17):
		var t := float(i) / 16.0
		points.append(base + Vector2(t * 70, -sin(t * PI) * 20) * scale)
	draw_polyline(points, Visuals.MOVE, maxf(1.0,1.5*scale), true)
	draw_line(base, base + Vector2(70,0)*scale, INK, maxf(1.0,scale), true)
	var lift: float = player.vault_fraction()
	var bar := base + Vector2(78,0)*scale
	draw_line(bar, bar - Vector2(0,20*scale), INK, maxf(1.0,scale), true)
	draw_circle(bar - Vector2(0,20*scale*lift), 3*scale, GOLD)
	draw_string(font, base + Vector2(0,19)*scale, "LOW VAULT", HORIZONTAL_ALIGNMENT_LEFT, 95*scale, maxi(10,roundi(13*scale)), Visuals.MOVE)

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

func session_buttons() -> Array[Dictionary]:
	var duel = get_node_or_null("../../DuelSession")
	if duel == null or duel.phase == "ACTIVE":
		return []
	var layout := Portrait.calculate(size,additional_safe_insets)
	var safe: Rect2 = layout.safe
	var s: float = layout.scale
	var buttons: Array[Dictionary] = []
	if duel.phase == "RESULT":
		buttons.append({"command":"again","label":"RETURN TO INSPECTION","rect":Rect2(Vector2(safe.position.x,safe.end.y-62*s),Vector2(safe.size.x,56*s))})
		return buttons
	var p = duel.prefs
	var labels := [
		["headgear","HEAD  ·  "+str(p.kit.headgear).replace("_"," ").to_upper()],
		["body","SHIRT  ·  "+str(p.kit.body).to_upper()],
		["gloves","HANDS  ·  "+str(p.kit.gloves).to_upper()],
		["coat","COAT  ·  "+str(p.kit.coat).to_upper()],
		["hand","HAND  ·  "+("LEFT" if p.hand == 1 else "RIGHT")],
		["weapon",loadout_name.to_upper()],
		["calibrate","CANCEL CALIBRATION" if duel.calibration else "CALIBRATE SWIPE"],
		["haptic","HAPTICS  ·  "+("ON" if p.haptics else "OFF")],
		["swipe","SWIPE  ·  %d px" % p.swipe],
		["hold","HOLD  ·  %d ms" % p.hold_ms],
		["gain","AIM  ·  %.3f" % p.sensitivity],
		["reset","RESET CALIBRATION"],
		["practice","SOLO PRACTICE"],
		["duel","START DUEL"],
	]
	var cell_width := (safe.size.x-8*s)/2
	for i in range(labels.size()):
		var x: float = safe.position.x+(i%2)*(cell_width+8*s)
		var y: float = safe.end.y-7*44*s+floori(i/2.0)*44*s
		buttons.append({"command":labels[i][0],"label":labels[i][1],"rect":Rect2(Vector2(x,y),Vector2(cell_width,40*s))})
	return buttons

func draw_session(duel: Node) -> void:
	var layout := Portrait.calculate(size,additional_safe_insets)
	var safe: Rect2 = layout.safe
	var s: float = layout.scale
	var title_pos := safe.position + Vector2(12,32)*s
	draw_rect(Rect2(safe.position,Vector2(safe.size.x,100*s)),PANEL)
	draw_string(font,title_pos,"OVERCOAT   /   "+duel.phase,HORIZONTAL_ALIGNMENT_LEFT,safe.size.x-24*s,roundi(21*s),GOLD)
	var line: String = "STARTS IN %02d : %02d" % [ceili(duel.remaining)/60,ceili(duel.remaining)%60] if duel.phase == "INSPECTION" else duel.outcome
	draw_string(font,title_pos+Vector2(0,37)*s,line,HORIZONTAL_ALIGNMENT_LEFT,safe.size.x-24*s,roundi(25*s),INK)
	if duel.calibration:
		draw_rect(Rect2(Vector2(safe.position.x,160*s),Vector2(safe.size.x,110*s)),PANEL)
		draw_string(font,Vector2(safe.position.x,194*s),"Swipe naturally in the open area.",HORIZONTAL_ALIGNMENT_CENTER,safe.size.x,roundi(20*s),INK)
		draw_string(font,Vector2(safe.position.x,226*s),"Your length and timing set the controls.",HORIZONTAL_ALIGNMENT_CENTER,safe.size.x,roundi(16*s),GOLD)
	for item in session_buttons():
		draw_rect(item.rect,Color("#674a32") if item.command in ["duel","again"] else PANEL)
		draw_rect(item.rect,GOLD,false,1.0)
		draw_string(font,item.rect.position+Vector2(4*s,26*s),item.label,HORIZONTAL_ALIGNMENT_CENTER,item.rect.size.x-8*s,roundi(15*s),INK)

func draw_duel_top(duel: Node, top: Rect2, scale: float) -> void:
	top.size.y = 118*scale
	draw_rect(top,PANEL)
	var x := top.position.x+12*scale
	var w := top.size.x-24*scale
	var y := top.position.y
	draw_string(font,Vector2(x,y+22*scale),"PRACTICE" if duel.practice else "OFFLINE DUEL",HORIZONTAL_ALIGNMENT_LEFT,w,roundi(18*scale),GOLD)
	draw_string(font,Vector2(x,y+22*scale),"%02d:%02d" % [round_seconds/60,round_seconds%60],HORIZONTAL_ALIGNMENT_RIGHT,w,roundi(18*scale),INK)
	var half := (w-12*scale)/2
	for i in range(2):
		var val: int = round_health if i == 0 else duel.player_health
		var hx := x+i*(half+12*scale)
		var r := Rect2(Vector2(hx,y+31*scale),Vector2(half,8*scale))
		draw_rect(r,Color("#313536"))
		draw_rect(Rect2(r.position,Vector2(r.size.x*clampf(val/100.0,0,1),r.size.y)),GOLD if i==0 else Color("#c2d1d4"))
		draw_string(font,Vector2(hx,y+56*scale),("%s %d" % ["TARGET" if duel.practice else "RIVAL",val]) if i==0 else "YOU %d" % val,HORIZONTAL_ALIGNMENT_LEFT,half,roundi(14*scale),INK)
	var button := loadout_rect()
	var offset := 176*scale if rig.preferred_hand == 1 else 0.0
	var gesture := Visuals.descriptor(router.machine.state)
	Visuals.draw_icon(self,Vector2(x+offset+8*scale,y+80*scale),6*scale,gesture.shape,gesture.color)
	draw_string(font,Vector2(x+offset+19*scale,y+84*scale),gesture.label,HORIZONTAL_ALIGNMENT_LEFT,w-190*scale,roundi(15*scale),gesture.color)
	for i in range(player.max_air_redirects):
		var pr := Rect2(Vector2(x+offset+(112+i*15)*scale,y+72*scale),Vector2(11,11)*scale)
		draw_rect(pr,GOLD,i<player.air_redirects_remaining)
		if i>=player.air_redirects_remaining:
			draw_line(pr.position,pr.end,INK,1.0)
	draw_string(font,Vector2(x+offset,y+106*scale),round_result if not round_result.is_empty() else "KICK %d/1" % player.wall_kicks_remaining,HORIZONTAL_ALIGNMENT_LEFT,w-180*scale,roundi(13*scale),INK)
	draw_rect(button,Color("#33382e"))
	draw_rect(button,GOLD,false,1)
	draw_string(font,button.position+Vector2(6,27)*scale,loadout_name+"  ›",HORIZONTAL_ALIGNMENT_CENTER,button.size.x-12*scale,roundi(15*scale),INK)
