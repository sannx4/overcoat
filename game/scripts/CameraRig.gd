extends Node3D
## Gameplay yaw/pitch remain independent from camera-only comfort motion.
@export_range(0.0005, 0.012, 0.0001) var sensitivity := 0.0035
@export_range(0.0005, 0.012, 0.0001) var scoped_sensitivity := 0.0018
@export_enum("Right", "Left") var preferred_hand := 0
@export var pitch_limit_degrees := 80.0
@export_group("Comfort")
@export var reduced_motion := false
@export_range(0.0, 8.0) var max_bank_degrees := 4.0
@export_range(0.0, 4.0) var air_bank_limit_degrees := 2.0
@export_range(0.0, 10.0) var max_fov_pulse := 4.0
@export_range(0.0, 0.10) var max_landing_settle := 0.04
@export_group("Scope")
@export var focus_profiles: Array[Resource] = [preload("res://resources/focus/long_glass.tres"), preload("res://resources/focus/iron_sight.tres"), preload("res://resources/focus/brass_heavy.tres")]
@export_range(1.0, 30.0) var scope_response := 16.0
var profile_index := 0
var focus_fov := 64.0
@onready var pitch_pivot: Node3D = $Pitch
@onready var camera: Camera3D = $Pitch/Camera3D
var yaw: float = 0.0
var pitch: float = 0.0
var aiming := false
var bank := 0.0
var pulse := 0.0
var settle := 0.0
var _bank_target := 0.0
var _pulse_target := 0.0
var _settle_target := 0.0
var _base_fov := 64.0
var _camera_origin := Vector3.ZERO

func _ready() -> void:
	_base_fov = camera.fov
	focus_fov = _base_fov
	_camera_origin = camera.position
	Bootstrap.reset_requested.connect(reset_look)

func look_delta(delta_pixels: Vector2) -> void:
	if not delta_pixels.is_finite():
		return
	var rate := scoped_sensitivity if aiming else sensitivity
	# Handedness changes presentation only; never mirror the physical delta.
	yaw = wrapf(yaw - delta_pixels.x * rate, -PI, PI)
	var limit := deg_to_rad(pitch_limit_degrees)
	pitch = clampf(pitch - delta_pixels.y * rate, -limit, limit)
	rotation.y = yaw
	pitch_pivot.rotation.x = pitch

func set_aiming(value: bool) -> void:
	if aiming == value:
		return
	aiming = value
	if aiming:
		# Transfer any remaining dash pulse into the interpolated FOV; visual
		# zoom begins at exactly the currently rendered FOV.
		focus_fov = camera.fov
		pulse = 0.0
		_bank_target = 0.0
		_pulse_target = 0.0
		_settle_target = 0.0
		apply_visual()

func reset_look() -> void:
	aiming = false
	focus_fov = _base_fov
	yaw = 0.0
	pitch = 0.0
	rotation.y = 0.0
	pitch_pivot.rotation.x = 0.0
	clear_comfort()

func aim_origin() -> Vector3:
	return camera.global_position

func aim_direction() -> Vector3:
	# Camera-only bank cannot alter the unrolled gameplay aim axis.
	return -pitch_pivot.global_transform.basis.z.normalized()

func camera_relative_direction(input: Vector2) -> Vector3:
	var flat := global_transform.basis * Vector3(input.x, 0.0, input.y)
	flat.y = 0.0
	return flat.normalized() if flat.length_squared() > 0.0 else Vector3.ZERO

func dash_feedback(world_direction: Vector3) -> void:
	if reduced_motion or aiming:
		return
	var local := global_transform.basis.inverse() * world_direction.normalized()
	# Replace targets, never accumulate impulses on successive dashes.
	_bank_target = -clampf(local.x, -1.0, 1.0) * deg_to_rad(max_bank_degrees)
	_pulse_target = max_fov_pulse

func landing_feedback() -> void:
	if not reduced_motion and not aiming:
		_settle_target = -max_landing_settle

func clear_comfort() -> void:
	bank = 0.0
	pulse = 0.0
	settle = 0.0
	_bank_target = 0.0
	_pulse_target = 0.0
	_settle_target = 0.0
	if is_instance_valid(camera):
		apply_visual()

func set_reduced_motion(value: bool) -> void:
	reduced_motion = value
	if value:
		clear_comfort()

func apply_visual() -> void:
	camera.rotation.z = bank
	camera.position = _camera_origin + Vector3(0, settle, 0)
	camera.fov = focus_fov + pulse

func step_comfort(delta: float) -> void:
	if reduced_motion:
		clear_comfort()
		return
	var dt := clampf(delta, 0.0, 0.1)
	var ease := 1.0 - exp(-dt * 22.0)
	bank = lerpf(bank, _bank_target, ease)
	# The low vault uses a steadier horizon without changing physical aim.
	if get_parent().get("air_sequence_active") == true:
		var limit := deg_to_rad(minf(max_bank_degrees, air_bank_limit_degrees))
		bank = clampf(bank, -limit, limit)
	pulse = lerpf(pulse, _pulse_target, ease)
	settle = lerpf(settle, _settle_target, ease)
	var decay := exp(-dt * 9.0)
	_bank_target *= decay
	_pulse_target *= decay
	_settle_target *= decay
	apply_visual()

func profile() -> Resource:
	if focus_profiles.is_empty():
		return null
	return focus_profiles[clampi(profile_index, 0, focus_profiles.size() - 1)]

func set_profile(index: int) -> bool:
	if aiming or index < 0 or index >= focus_profiles.size():
		return false
	profile_index = index
	return true

func scope_mask_visible() -> bool:
	var selected := profile()
	return aiming and selected != null and selected.scope_mask

func step_scope(delta: float) -> void:
	var selected := profile()
	var target := clampf(float(selected.focused_fov), 20.0, _base_fov) if aiming and selected != null else _base_fov
	focus_fov = lerpf(focus_fov, target, 1.0 - exp(-clampf(delta, 0.0, 0.1) * scope_response))
	if absf(focus_fov - target) < 0.01:
		focus_fov = target
	apply_visual()

func _process(delta: float) -> void:
	var axis := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if axis != Vector2.ZERO:
		look_delta(axis * delta * 380.0)
	step_comfort(delta)
	step_scope(delta)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_M:
			set_reduced_motion(not reduced_motion)
		elif event.physical_keycode == KEY_H:
			var prefs := get_node_or_null("../../Preferences")
			if prefs != null:
				prefs.hand = 1 - preferred_hand
				prefs.commit()
			else:
				preferred_hand = 1 - preferred_hand
		elif event.physical_keycode == KEY_F and not focus_profiles.is_empty():
			var loadout := get_node_or_null("../../Loadout")
			if loadout != null:
				loadout.cycle()
