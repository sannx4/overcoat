extends Node
const Recorder = preload("res://scripts/PointerRecorder.gd")
const Machine = preload("res://scripts/GestureMachine.gd")
const Gate = preload("res://scripts/ShotGate.gd")
var shot_gate := Gate.new()
@export_range(0, 2000, 10) var shot_cooldown_ms := 350
var last_shot: Dictionary = {}
var loadout_pointer := Recorder.NO_POINTER
var recorder := Recorder.new()
var machine := Machine.new()
@export var dead_zone := 24.0
@export var hold_ms := 200
@export var stationary_slop := 4.0
@export_range(0.75, 0.98, 0.01) var cancel_zone_ratio := 0.90
@onready var camera_rig: Node3D = get_node("../Player/CameraRig")
@onready var player: CharacterBody3D = get_node("../Player")
signal recorded(sample: Dictionary)
signal shot_fired(command: Dictionary)

func _ready() -> void:
	Bootstrap.cancel_requested.connect(cancel_active)
	Bootstrap.reset_requested.connect(reset_input)
	machine.configure(dead_zone, hold_ms, stationary_slop)
	shot_gate.cooldown_ms = shot_cooldown_ms
	machine.action_emitted.connect(_on_action)
	machine.state_changed.connect(_on_state)
	get_viewport().size_changed.connect(_update_cancel_zone)
	_update_cancel_zone()

func _input(event: InputEvent) -> void:
	var duel := get_node_or_null("../DuelSession")
	if duel != null and duel.route_ui(event):
		get_viewport().set_input_as_handled()
		return
	if duel != null and not duel.combat_allowed():
		return
	if _route_loadout(event):
		get_viewport().set_input_as_handled()
		return
	var now := Time.get_ticks_msec()
	var accepted := false
	if event is InputEventScreenTouch:
		if event.canceled:
			accepted = recorder.cancel(event.index, now)
		elif event.pressed:
			accepted = recorder.begin(event.index, event.position, now)
		else:
			accepted = recorder.end(event.index, event.position, now)
	elif event is InputEventScreenDrag:
		accepted = recorder.move(event.index, event.position, now)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.pressed:
			accepted = recorder.begin(Recorder.MOUSE_POINTER, event.position, now)
		else:
			accepted = recorder.end(Recorder.MOUSE_POINTER, event.position, now)
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		accepted = recorder.move(Recorder.MOUSE_POINTER, event.position, now)
	if accepted:
		_publish()
		get_viewport().set_input_as_handled()

func _route_loadout(event: InputEvent) -> bool:
	# Pointer-owned HUD control: no press/release can leak into a swipe.
	var hud := get_node_or_null("../Overlay/GestureHUD")
	if hud == null:
		return false
	var id := Recorder.NO_POINTER
	var point := Vector2.ZERO
	var down := false
	var up := false
	var canceled := false
	if event is InputEventScreenTouch:
		id = event.index
		point = event.position
		down = event.pressed and not event.canceled
		up = not event.pressed or event.canceled
		canceled = event.canceled
	elif event is InputEventScreenDrag:
		id = event.index
		point = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		id = Recorder.MOUSE_POINTER
		point = event.position
		down = event.pressed
		up = not event.pressed
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		id = Recorder.MOUSE_POINTER
		point = event.position
	if id == Recorder.NO_POINTER:
		return false
	if loadout_pointer != Recorder.NO_POINTER:
		if up and loadout_pointer == id:
			loadout_pointer = Recorder.NO_POINTER
			if not canceled and hud.loadout_hit(point):
				get_node("../Loadout").cycle()
		return true
	if down and recorder.active_id == Recorder.NO_POINTER and hud.loadout_hit(point):
		loadout_pointer = id
		return true
	return false

func _publish() -> void:
	var sample: Dictionary = recorder.samples.back()
	match sample.phase:
		"down": machine.press(sample.id, sample.position, sample.time)
		"move": machine.move(sample.id, sample.position, sample.time)
		"up": machine.release(sample.id, sample.position, sample.time)
		"cancel": machine.cancel(sample.id, sample.time)
	recorded.emit(sample)
	if machine.state == "CANCEL" and recorder.active_id != Recorder.NO_POINTER:
		if recorder.cancel(recorder.active_id, sample.time):
			recorded.emit(recorder.samples.back())

func _update_cancel_zone() -> void:
	machine.cancel_zone_y = get_viewport().get_visible_rect().size.y * cancel_zone_ratio

func _on_state(next: String) -> void:
	camera_rig.set_aiming(next == "AIM")
	if next == "CANCEL" or next == "RELEASE" or next == "IDLE":
		shot_gate.disarm()

func _process(_delta: float) -> void:
	machine.advance(Time.get_ticks_msec())

func _on_action(action: Dictionary) -> void:
	var duel := get_node_or_null("../DuelSession")
	if duel != null and not duel.combat_allowed():
		return
	if action.type == "DASH":
		player.queue_dash(Vector2(action.dx, action.dy), dead_zone)
	elif action.type == "AIM_DELTA":
		camera_rig.look_delta(Vector2(action.dx, action.dy))
	elif action.type == "AIM_ENTER" and machine.state == "AIM":
		shot_gate.arm()
	elif action.type == "SHOT" and machine.state == "AIM":
		var profile: Resource = camera_rig.profile()
		var profile_id := str(profile.profile_id) if profile != null else "default"
		var command := shot_gate.release(int(action.time), camera_rig.aim_origin(), camera_rig.aim_direction(), profile_id)
		if not command.is_empty():
			last_shot = command
			shot_fired.emit(command)
			var prefs := get_node_or_null("../Preferences")
			if prefs != null:
				prefs.pulse()
	elif action.type == "CANCEL":
		shot_gate.disarm()
		shot_gate.status = "CANCELED"

func reset_input() -> void:
	cancel_active()
	recorder.samples.clear()
	machine.reset()
	shot_gate.reset()
	last_shot = {}

func cancel_active() -> void:
	loadout_pointer = Recorder.NO_POINTER
	if recorder.cancel(recorder.active_id, Time.get_ticks_msec()):
		_publish()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		cancel_active()
