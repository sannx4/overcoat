extends CharacterBody3D
## Day 007: camera-relative dash, bounded horizontal speed and travel.
const Solver = preload("res://scripts/DashSolver.gd")

@export_group("Gravity")
@export var gravity: float = 18.0
@export var max_fall_speed: float = 25.0
@export_group("Dash")
@export_range(4.0, 150.0, 1.0) var dash_dead_zone := 24.0
@export_range(25.0, 500.0, 1.0) var max_swipe_pixels := 180.0
@export_range(0.1, 25.0, 0.1) var min_dash_speed := 8.0
@export_range(0.1, 25.0, 0.1) var max_dash_speed := 13.0
@export_range(0.0, 10.0, 0.1) var ground_damping := 5.0
@export_range(0.0, 1.0, 0.01) var velocity_carry := 0.25
@export_range(0.1, 12.0, 0.1) var max_dash_distance := 5.0

@onready var camera_rig: Node3D = $CameraRig
var spawn_position: Vector3
var grounded := false
var _pending_target := Vector3.ZERO
var dash_remaining := 0.0
var last_move_result := "READY"
var accepted_dashes := 0

func _ready() -> void:
	spawn_position = global_position
	Bootstrap.reset_requested.connect(reset_to_spawn)
	floor_snap_length = 0.15
	floor_max_angle = deg_to_rad(45.0)

func queue_dash(screen_delta: Vector2, input_dead_zone: float = -1.0) -> bool:
	# Capture yaw at input time. The single-slot queue prevents same-tick spam.
	var threshold := dash_dead_zone if input_dead_zone < 0.0 else input_dead_zone
	var target := Solver.solve(screen_delta, camera_rig.global_transform.basis, threshold, max_swipe_pixels, min_dash_speed, max_dash_speed)
	if target.is_zero_approx():
		last_move_result = "BELOW_THRESHOLD"
		return false
	if not _pending_target.is_zero_approx():
		last_move_result = "INPUT_PENDING"
		return false
	_pending_target = target
	return true

func _consume_dash() -> void:
	if _pending_target.is_zero_approx():
		return
	var target := _pending_target
	_pending_target = Vector3.ZERO
	velocity = Solver.apply_impulse(velocity, target, velocity_carry, max_dash_speed)
	dash_remaining = max_dash_distance
	accepted_dashes += 1
	last_move_result = "DASH"

func _physics_process(delta: float) -> void:
	_consume_dash()
	if not grounded:
		velocity.y = maxf(velocity.y - gravity * delta, -max_fall_speed)
	else:
		velocity.y = 0.0
	_limit_horizontal_travel(delta)
	var before := global_position
	move_and_slide()
	grounded = is_on_floor()
	_charge_travel(before)
	_damp_horizontal(delta, ground_damping)
	if global_position.y < -10.0:
		reset_to_spawn()

func _limit_horizontal_travel(delta: float) -> void:
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	flat = flat.limit_length(minf(max_dash_speed, dash_remaining / maxf(delta, 0.000001)))
	velocity.x = flat.x
	velocity.z = flat.z

func _charge_travel(before: Vector3) -> void:
	var displacement := global_position - before
	displacement.y = 0.0
	dash_remaining = maxf(0.0, dash_remaining - displacement.length())

func _damp_horizontal(delta: float, damping: float) -> void:
	var factor := exp(-maxf(damping, 0.0) * delta)
	velocity.x *= factor
	velocity.z *= factor
	if Vector2(velocity.x, velocity.z).length() < 0.02:
		velocity.x = 0.0
		velocity.z = 0.0

func reset_to_spawn() -> void:
	velocity = Vector3.ZERO
	global_position = spawn_position
	grounded = false
	_pending_target = Vector3.ZERO
	dash_remaining = 0.0
	accepted_dashes = 0
	last_move_result = "READY"
