extends CharacterBody3D
## Offline rival: navigation and collision-limited movement, same game weapon
## gate, catalog, region resolver and cooldown as the human. No omniscience.
const Gate = preload("res://scripts/ShotGate.gd")
const Catalog = preload("res://scripts/WeaponCatalog.gd")
const Dash = preload("res://scripts/DashSolver.gd")
var gate := Gate.new()
var state := "PATROL"
var enabled := false
var profile: Resource = Catalog.by_id("iron_sight")
var player: CharacterBody3D
var resolver: Node3D
var session: Node
var navigator: NavigationAgent3D
var waypoint := 0
var elapsed := 0.0
var focus := 0.0
var recovery := 0.0
var retry := 0.0
var stuck := 0.0
var last_position := Vector3.ZERO
var seen_position := Vector3.ZERO
var destinations: Array[Vector3] = [Vector3(0,0,-3),Vector3(5,0,-4),Vector3(6,0,1),Vector3(-1,0,-8),Vector3(-6,0,-2)]
signal attack(result: Dictionary)
var shots := 0
var legal_hits := 0

func setup(actor: CharacterBody3D, ray: Node3D, duel: Node) -> void:
	player = actor
	resolver = ray
	session = duel
	gate.cooldown_ms = profile.cooldown_ms
	collision_layer = 16
	collision_mask = 1 | 2
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.72
	capsule.radius = .32
	shape.shape = capsule
	shape.position.y = .86
	add_child(shape)
	navigator = NavigationAgent3D.new()
	navigator.path_desired_distance = .45
	navigator.target_desired_distance = .55
	navigator.radius = .4
	add_child(navigator)
	floor_snap_length = .15

func reset_at(at: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	state = "PATROL"
	gate.reset()
	elapsed = 0
	focus = 0
	recovery = 0
	retry = 0
	stuck = 0
	waypoint = 0
	shots = 0
	legal_hits = 0
	last_position = at
	seen_position = at
	if is_instance_valid(navigator):
		navigator.target_position = destinations[0]

func visible_player() -> bool:
	if not is_instance_valid(player):
		return false
	var origin := global_position + Vector3.UP * 1.45
	var target := player.global_position + Vector3.UP * .28
	if origin.distance_to(target) > 15.0:
		return false
	var q := PhysicsRayQueryParameters3D.create(origin,target,1 | 2,[get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return not hit.is_empty() and hit.collider == player

func try_shot(now_ms: int) -> bool:
	if not enabled or not visible_player() or not session.combat_allowed():
		gate.disarm()
		return false
	var origin := global_position + Vector3.UP * 1.45
	seen_position = player.global_position
	var target := seen_position + Vector3.UP * .2
	gate.arm()
	var command := gate.release(now_ms,origin,target-origin,profile.profile_id)
	if command.is_empty():
		return false
	shots += 1
	var result: Dictionary = resolver.resolve_rival(command)
	if result.kind == "TARGET":
		legal_hits += 1
	attack.emit(result)
	return true

func route_to(target: Vector3) -> void:
	if not is_instance_valid(navigator):
		return
	var map := navigator.get_navigation_map()
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		return
	navigator.target_position = NavigationServer3D.map_get_closest_point(map,target)

func _physics_process(delta: float) -> void:
	if not enabled or not is_instance_valid(player) or not session.combat_allowed():
		return
	elapsed += delta
	retry = maxf(0,retry-delta)
	recovery = maxf(0,recovery-delta)
	var seen := visible_player()
	if seen:
		seen_position = player.global_position
	var direction := Vector3.ZERO
	if recovery > 0:
		state = "RECOVERY"
	elif seen and global_position.distance_to(seen_position) < 10.0:
		state = "FOCUS"
		focus += delta
		if focus >= .95:
			try_shot(roundi(elapsed*1000))
			recovery = 1.1
			focus = 0
			state = "EVADE"
			waypoint = (waypoint + 1) % destinations.size()
			route_to(destinations[waypoint])
	else:
		state = "PATROL"
		focus = 0
	if state != "FOCUS" and NavigationServer3D.map_get_iteration_id(navigator.get_navigation_map()) > 0:
		if navigator.is_navigation_finished() or stuck > .75:
			waypoint = (waypoint + 1) % destinations.size()
			stuck = 0
			route_to(destinations[waypoint])
		var next := navigator.get_next_path_position()
		direction = next - global_position
		direction.y = 0
		direction = direction.normalized()
		if direction.length_squared() > .001:
			# The rival uses the same bounded impulse helper as player evasion.
			var speed := 4.0 if state == "EVADE" else 2.8
			var v := Dash.apply_impulse(Vector3(velocity.x,0,velocity.z), direction*speed,.1,speed)
			velocity.x = v.x
			velocity.z = v.z
		else:
			velocity.x = 0
			velocity.z = 0
	else:
		velocity.x = 0
		velocity.z = 0
	velocity.y = maxf(-12,velocity.y-18*delta) if not is_on_floor() else -.01
	move_and_slide()
	if direction.length_squared() > .01 and global_position.distance_to(last_position) < .005:
		stuck += delta
	else:
		stuck = 0
	last_position = global_position
	var visual := get_node_or_null("ClearTarget/HeroVisual") as Node3D
	if visual != null:
		var facing := seen_position-global_position if seen else direction
		if absf(facing.x)+absf(facing.z)>.05:
			visual.rotation.y = lerp_angle(visual.rotation.y,atan2(facing.x,facing.z),minf(delta*5,1))
		visual.position.y = -1.16 + sin(elapsed*12)*.022 if direction.length_squared()>.01 else -1.16
