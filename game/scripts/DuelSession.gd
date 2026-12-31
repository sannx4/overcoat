extends Node
## Owns phase and permissions. UI is an observer and a command source only.
const Rival = preload("res://scripts/RivalController.gd")
const Nav = preload("res://scripts/ArenaNavigation.gd")
const Regions = preload("res://scripts/PracticeHitRegions.gd")
const Cosmetic = preload("res://scripts/CosmeticVisual.gd")
const Catalog = preload("res://scripts/WeaponCatalog.gd")
const HERO = preload("res://assets/characters/anonymous_hero.glb")
const INSPECTION_SECONDS := 60.0
const PLAYER_SPAWN := Vector3(0,.87,5.5)
const RIVAL_SPAWN := Vector3(0,0,-6)
var phase := "INSPECTION"
var remaining := INSPECTION_SECONDS
var player_health := 100
var outcome := ""
var practice := false
var calibration := false
var calibration_start := Vector2.ZERO
var inspect_last := Vector2.ZERO
var calibration_at := 0
var calibration_owner := -999
var pointer := -999
var pressed_command := ""
var bot: CharacterBody3D
var nav: NavigationRegion3D
var preview: Node3D
var last_enemy_id := 0
@onready var arena: Node3D = get_parent()
@onready var player: CharacterBody3D = $"../Player"
@onready var router: Node = $"../InputRouter"
@onready var round_state: Node = $"../RoundState"
@onready var resolver: Node3D = $"../ShotResolver"
@onready var prefs: Node = $"../Preferences"
@onready var rig: Node3D = player.get_node("CameraRig")
signal phase_changed(next: String)

func _ready() -> void:
	set_physics_process(false)
	_initialize_duel.call_deferred()

func _initialize_duel() -> void:
	# Reparent the existing hero and its independent hit areas into the rival.
	var target: Node3D = arena.get_node("ClearTarget")
	bot = Rival.new()
	bot.name = "OfflineRival"
	arena.add_child(bot)
	bot.setup(player,resolver,self)
	target.reparent(bot,false)
	target.position = Vector3(0,1.16,0)
	bot.attack.connect(enemy_impact)
	nav = Nav.new()
	nav.name = "ArenaNavigation"
	arena.add_child(nav)
	nav.bake_arena(arena)
	build_player_regions()
	preview = HERO.instantiate() as Node3D
	preview.name = "OutfitPreview"
	arena.add_child(preview)
	preview.position = Vector3(0,0,2.5)
	preview.rotation.y = 0
	prefs.changed.connect(refresh_outfit)
	round_state.status_changed.connect(on_status)
	Bootstrap.reset_requested.connect(begin_inspection)
	begin_inspection()
	set_physics_process(true)

func build_player_regions() -> void:
	for definition in Regions.REGIONS:
		var area := Area3D.new()
		area.name = "Player"+definition[1]
		area.position = definition[2] + Vector3.UP*.30
		area.collision_layer = 8
		area.collision_mask = 0
		area.monitoring = false
		area.monitorable = false
		area.add_to_group("practice_target")
		area.set_meta("hit_region",definition[0])
		area.set_meta("hit_priority",definition[4])
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = definition[3]
		col.shape = box
		area.add_child(col)
		player.add_child(area)

func refresh_outfit() -> void:
	Cosmetic.apply(preview,prefs.kit)
	var view := rig.get_node("Pitch/Camera3D/ViewModelRoot")
	view.apply_cosmetics(prefs.kit)

func combat_allowed() -> bool:
	return phase == "ACTIVE"

func clear_action() -> void:
	router.reset_input()
	resolver.reset()
	player.velocity = Vector3.ZERO
	player._pending_target = Vector3.ZERO
	player.dash_remaining = 0.0
	bot.velocity = Vector3.ZERO
	bot.enabled = false
	rig.reset_look()
	pointer = -999
	pressed_command = ""
	calibration = false
	calibration_owner = -999

func begin_inspection() -> void:
	phase = "CLEANUP"
	clear_action()
	player.spawn_position = PLAYER_SPAWN
	player.reset_to_spawn()
	bot.reset_at(RIVAL_SPAWN)
	round_state.reset()
	last_enemy_id = 0
	player_health = 100
	practice = false
	outcome = ""
	remaining = INSPECTION_SECONDS
	phase = "INSPECTION"
	round_state.set_physics_process(false)
	bot.hide()
	arena.get_node("OccludedTarget").hide()
	for area: Area3D in arena.get_node("OccludedTarget").find_children("*","Area3D",true,false):
		area.collision_layer = 0
	preview.show()
	rig.get_node("Pitch/Camera3D/ViewModelRoot").hide()
	refresh_outfit()
	phase_changed.emit(phase)

func start_round(is_practice := false) -> void:
	if phase != "INSPECTION":
		return
	clear_action()
	practice = is_practice
	preview.hide()
	rig.get_node("Pitch/Camera3D/ViewModelRoot").show()
	bot.show()
	player.reset_to_spawn()
	bot.reset_at(RIVAL_SPAWN)
	player_health = 100
	last_enemy_id = 0
	round_state.reset()
	round_state.set_physics_process(true)
	phase = "ACTIVE"
	bot.enabled = not practice
	Cosmetic.apply(bot.get_node("ClearTarget/HeroVisual"),{"headgear":"none","body":"pinstripe" if practice else "slate","gloves":"bare","coat":"none"})
	bot.route_to(bot.destinations[0])
	phase_changed.emit(phase)

func enemy_impact(result: Dictionary) -> void:
	if not combat_allowed() or practice:
		return
	var id := int(result.get("id",0))
	if id <= last_enemy_id:
		return
	last_enemy_id = id
	var weapon := Catalog.by_id(str(result.get("profile_id","")))
	if result.get("kind") == "TARGET" and weapon != null:
		player_health = maxi(0,player_health-weapon.damage_for(str(result.get("region",""))))
		prefs.pulse()
		if player_health <= 0:
			finish("RIVAL WINS")

func on_status(status: String) -> void:
	if phase != "ACTIVE":
		return
	if status == "COMPLETE":
		finish("PRACTICE COMPLETE" if practice else "DUEL WON")
	elif status == "TIME UP":
		finish("TIME UP" if practice else ("DUEL WON" if player_health > round_state.health else "RIVAL WINS" if player_health < round_state.health else "DRAW"))

func finish(result: String) -> void:
	if not combat_allowed():
		return
	phase = "RESULT"
	outcome = result
	round_state.status = "COMPLETE"
	round_state.set_physics_process(false)
	clear_action()
	phase_changed.emit(phase)

func step(delta: float) -> void:
	if phase == "INSPECTION":
		remaining = maxf(0,remaining-maxf(delta,0))
		if remaining <= 0:
			start_round()

func _physics_process(delta: float) -> void:
	step(delta)

func command_at(point: Vector2) -> String:
	var hud := arena.get_node("Overlay/GestureHUD")
	for item in hud.session_buttons():
		if item.rect.has_point(point):
			return item.command
	return ""

func route_ui(event: InputEvent) -> bool:
	if phase == "ACTIVE":
		return false
	var id := -999
	var down := false
	var up := false
	var cancel := false
	var point := Vector2.ZERO
	if event is InputEventScreenTouch:
		id = event.index
		point = event.position
		down = event.pressed and not event.canceled
		up = not event.pressed or event.canceled
		cancel = event.canceled
	elif event is InputEventScreenDrag:
		id = event.index
		point = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		id = -1
		point = event.position
		down = event.pressed
		up = not event.pressed
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		id = -1
		point = event.position
	if id == -999:
		return false
	if down and pointer == -999:
		pointer = id
		pressed_command = command_at(point)
		inspect_last = point
		if calibration and pressed_command.is_empty():
			calibration_start = point
			calibration_at = Time.get_ticks_msec()
			calibration_owner = id
	elif not up and pointer == id and phase == "INSPECTION" and pressed_command.is_empty() and not calibration:
		rig.look_delta(point-inspect_last)
		inspect_last = point
	elif up and pointer == id:
		if not cancel:
			if calibration_owner == id:
				var length := point.distance_to(calibration_start)
				if length >= 12:
					# Use a fraction of the natural swipe as activation threshold.
					var timing := Time.get_ticks_msec()-calibration_at
					prefs.calibrate(length*.28,clampi(timing/2,100,650),.0035*120.0/maxf(length,40))
					calibration = false
			elif not pressed_command.is_empty() and pressed_command == command_at(point):
				run_command(pressed_command)
		pointer = -999
		calibration_owner = -999
		pressed_command = ""
	return true

func run_command(command: String) -> void:
	match command:
		"duel": start_round()
		"practice": start_round(true)
		"again": begin_inspection()
		"hand":
			prefs.hand = 1-prefs.hand
			prefs.commit()
		"weapon": arena.get_node("Loadout").cycle()
		"haptic":
			prefs.haptics = not prefs.haptics
			prefs.commit()
			prefs.pulse()
		"calibrate": calibration = not calibration
		"reset": prefs.reset_calibration()
		"swipe": prefs.calibrate(24 if prefs.swipe>=84 else prefs.swipe+12,prefs.hold_ms,prefs.sensitivity)
		"hold": prefs.calibrate(prefs.swipe,200 if prefs.hold_ms>=600 else prefs.hold_ms+75,prefs.sensitivity)
		"gain": prefs.calibrate(prefs.swipe,prefs.hold_ms,.002 if prefs.sensitivity>=.007 else prefs.sensitivity+.001)
		_:
			prefs.cycle(command)
			rig.reset_look()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		pointer = -999
		pressed_command = ""
		calibration_owner = -999
