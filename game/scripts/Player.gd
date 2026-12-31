extends CharacterBody3D
## Day 010: low vault, bounded midair redirects and collision-validated wall kick.
signal movement_feedback(world_vector: Vector3, kind: String)
const Solver = preload("res://scripts/DashSolver.gd")
const WallSolver = preload("res://scripts/WallKickSolver.gd")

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
@export_group("Acrobatic leap")
@export_range(0.1, 1.5, 0.01) var leap_height := 0.56
@export_range(0.0, 10.0, 0.1) var air_damping := 1.4
@export_group("Air redirects")
@export_range(0, 4, 1) var max_air_redirects := 2
@export_range(0.05, 0.4, 0.01) var redirect_cooldown := 0.10
@export_group("Wall kick")
@export_range(0.1, 1.0, 0.01) var kick_retention := 0.82
@export_range(0.0, 4.0, 0.1) var kick_vertical_floor := 1.7
@export_range(0.1, 10.0, 0.1) var kick_min_approach := 2.0
@export_range(0.1, 1.5, 0.05) var kick_clearance := 0.65
@export_range(0.05, 1.0, 0.05) var kick_cooldown := 0.20

@onready var camera_rig: Node3D = $CameraRig
var spawn_position: Vector3
var grounded := false
var _pending_target := Vector3.ZERO
var dash_remaining := 0.0
var last_move_result := "READY"
var accepted_dashes := 0
var landings := 0
var flight_time := 0.0
var flight_peak := 0.0
var _launch_y := 0.0
var air_redirects_remaining := 0
var air_sequence_active := false
var cooldown_remaining := 0.0
var accepted_redirects := 0
var rejected_redirects := 0
var wall_kicks_remaining := 0
var wall_kicks := 0
var wall_kick_rejections := 0
var _kick_cooldown_remaining := 0.0

func _ready() -> void:
	spawn_position = global_position
	Bootstrap.reset_requested.connect(reset_to_spawn)
	floor_snap_length = 0.15
	floor_max_angle = deg_to_rad(45.0)

func queue_dash(screen_delta: Vector2, input_dead_zone: float = -1.0) -> bool:
	# Capture yaw at input time. The single-slot queue prevents same-tick spam.
	var duel := get_node_or_null("../DuelSession")
	if duel != null and not duel.combat_allowed():
		return false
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
	if not grounded:
		if not air_sequence_active:
			last_move_result = "WAIT_FOR_LANDING"
			rejected_redirects += 1
			return
		if air_redirects_remaining <= 0:
			last_move_result = "NO_CHARGES"
			rejected_redirects += 1
			return
		if cooldown_remaining > 0.000001:
			last_move_result = "COOLDOWN"
			rejected_redirects += 1
			return
		air_redirects_remaining -= 1
		accepted_redirects += 1
		accepted_dashes += 1
		cooldown_remaining = redirect_cooldown
		velocity = Solver.apply_impulse(velocity, target, velocity_carry, max_dash_speed)
		dash_remaining = max_dash_distance
		last_move_result = "REDIRECT"
		movement_feedback.emit(Vector3(velocity.x, 0, velocity.z), last_move_result)
		camera_rig.dash_feedback(target)
		return
	velocity = Solver.apply_impulse(velocity, target, velocity_carry, max_dash_speed)
	# v = sqrt(2gh). No jump key: a valid grounded swipe launches the vault.
	velocity.y = sqrt(2.0 * maxf(gravity, 0.01) * leap_height)
	grounded = false
	air_sequence_active = true
	cooldown_remaining = redirect_cooldown
	flight_time = 0.0
	flight_peak = 0.0
	_launch_y = global_position.y
	dash_remaining = max_dash_distance
	accepted_dashes += 1
	last_move_result = "LEAP"
	movement_feedback.emit(Vector3(velocity.x, 0, velocity.z), last_move_result)
	camera_rig.dash_feedback(target)

func _physics_process(delta: float) -> void:
	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)
	_kick_cooldown_remaining = maxf(0.0, _kick_cooldown_remaining - delta)
	_consume_dash()
	if not grounded:
		velocity.y = maxf(velocity.y - gravity * delta, -max_fall_speed)
	else:
		velocity.y = 0.0
	_limit_horizontal_travel(delta)
	var before := global_position
	var was_grounded := grounded
	var incoming := velocity
	move_and_slide()
	grounded = is_on_floor()
	_charge_travel(before)
	if not was_grounded:
		flight_time += delta
		flight_peak = maxf(flight_peak, global_position.y - _launch_y)
		if grounded:
			landings += 1
			air_redirects_remaining = max_air_redirects
			wall_kicks_remaining = 1
			var completed_flight := air_sequence_active
			air_sequence_active = false
			cooldown_remaining = 0.0
			last_move_result = "LANDED"
			if completed_flight:
				camera_rig.landing_feedback()
	elif not grounded:
		# Falling from a platform also starts an airborne sequence.
		air_sequence_active = true
		flight_time = 0.0
		flight_peak = 0.0
		_launch_y = before.y
	if not grounded and air_sequence_active:
		_try_wall_kick(incoming)
	_damp_horizontal(delta, ground_damping if grounded else air_damping)
	if global_position.y < -10.0:
		reset_to_spawn()

func _try_wall_kick(incoming: Vector3) -> void:
	# move_and_slide() supplies real contact normals and colliders.
	var normals: Array[Vector3] = []
	var candidate := Vector3.ZERO
	var best_approach := 0.0
	for i in range(get_slide_collision_count()):
		var hit := get_slide_collision(i)
		var normal := WallSolver.horizontal_normal(hit.get_normal())
		if normal.is_zero_approx():
			continue
		normals.append(normal)
		var body := hit.get_collider()
		var approach := -Vector3(incoming.x, 0.0, incoming.z).dot(normal)
		if body is StaticBody3D and body.is_in_group("wall_kick") and approach > best_approach:
			candidate = normal
			best_approach = approach
	if candidate.is_zero_approx() or best_approach < kick_min_approach:
		return
	if wall_kicks_remaining <= 0 or _kick_cooldown_remaining > 0.000001:
		wall_kick_rejections += 1
		return
	var reflected := WallSolver.reflected_velocity(incoming, candidate, kick_retention, max_dash_speed, kick_min_approach)
	if reflected.is_zero_approx() or WallSolver.blocked_corner(candidate, normals) or dash_remaining < 0.05:
		wall_kick_rejections += 1
		last_move_result = "KICK_BLOCKED"
		return
	# Also sweep the capsule along the outgoing direction. A corner not yet
	# reported by move_and_slide must not turn into a wall-kick exploit.
	if test_move(global_transform, reflected.normalized() * kick_clearance, null, safe_margin, false, 4):
		wall_kick_rejections += 1
		last_move_result = "KICK_BLOCKED"
		return
	velocity.x = reflected.x
	velocity.z = reflected.z
	velocity.y = maxf(velocity.y, kick_vertical_floor)
	wall_kicks_remaining = 0
	wall_kicks += 1
	_kick_cooldown_remaining = kick_cooldown
	last_move_result = "WALL_KICK"
	movement_feedback.emit(Vector3(velocity.x, 0, velocity.z), last_move_result)
	camera_rig.dash_feedback(reflected)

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
	landings = 0
	flight_time = 0.0
	flight_peak = 0.0
	_launch_y = spawn_position.y
	air_redirects_remaining = 0
	air_sequence_active = false
	cooldown_remaining = 0.0
	accepted_redirects = 0
	rejected_redirects = 0
	wall_kicks_remaining = 0
	wall_kicks = 0
	wall_kick_rejections = 0
	_kick_cooldown_remaining = 0.0
	last_move_result = "READY"


func vault_fraction() -> float:
	if not air_sequence_active:
		return 0.0
	return clampf((global_position.y - _launch_y) / maxf(.01, leap_height), 0.0, 1.0)
