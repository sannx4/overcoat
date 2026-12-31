extends Node3D
## Local practice ray queries; result listeners own round state.
const REGION_TIE := 0.0001
const WORLD_MASK := 1
const TARGET_MASK := 4
const MAX_PENDING := 16
const MAX_MARKERS := 12
@export_range(1.0, 200.0, 1.0) var max_distance := 100.0
@export var show_markers := true
@onready var player: CharacterBody3D = $"../Player"
@onready var router: Node = $"../InputRouter"
var pending: Array[Dictionary] = []
var markers: Array[Dictionary] = []
var last_result: Dictionary = {}
var dropped := 0
signal impact_resolved(result: Dictionary)

func _ready() -> void:
	router.shot_fired.connect(enqueue)
	Bootstrap.reset_requested.connect(reset)

func enqueue(command: Dictionary) -> void:
	var duel := get_node_or_null("../DuelSession")
	if duel != null and not duel.combat_allowed():
		return
	if pending.size() >= MAX_PENDING:
		dropped += 1
		return
	pending.append(command.duplicate(true))

func _exclusions() -> Array[RID]:
	var ids: Array[RID] = [player.get_rid()]
	var view: Node = player.get_node("CameraRig/Pitch/Camera3D/ViewModelRoot")
	for child in view.find_children("*", "CollisionObject3D", true, false):
		ids.append(child.get_rid())
	return ids

func resolve(command: Dictionary) -> Dictionary:
	return _resolve(command, TARGET_MASK, _exclusions())

func resolve_rival(command: Dictionary) -> Dictionary:
	return _resolve(command, 8, [player.get_rid()])

func _resolve(command: Dictionary, target_mask: int, excluded: Array[RID]) -> Dictionary:
	var origin: Vector3 = command.origin
	var direction: Vector3 = command.direction
	if not origin.is_finite() or not direction.is_finite() or direction.length_squared() < 0.000001:
		return {"id": command.id, "kind": "INVALID", "position": origin, "distance": 0.0, "collider": "", "profile_id": command.get("profile_id", "")}
	var endpoint := origin + direction.normalized() * max_distance
	var query := PhysicsRayQueryParameters3D.create(origin, endpoint, WORLD_MASK | target_mask, excluded)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = true
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return {"id": command.id, "kind": "MISS", "position": endpoint, "distance": max_distance, "collider": "", "profile_id": command.get("profile_id", "")}
	# Only coincident nearest regions compete. Further regions never override
	# the closest hit; world geometry wins a coincident occlusion.
	var nearest := origin.distance_to(hit.position)
	var best := hit
	if _is_region(hit.collider, target_mask):
		var exclusions := query.exclude
		for _i in range(32):
			exclusions.append(hit.rid)
			query.exclude = exclusions
			hit = space.intersect_ray(query)
			if hit.is_empty() or origin.distance_to(hit.position) > nearest + REGION_TIE:
				break
			if not _is_region(hit.collider, target_mask):
				best = hit
				break
			if _region_precedes(hit.collider, best.collider):
				best = hit
	var collider: Object = best.collider
	var kind := "TARGET" if _is_region(collider, target_mask) else "WORLD"
	var target_name := str(collider.get_parent().name) if kind == "TARGET" and collider.has_meta("hit_region") else str(collider.name)
	return {"id": command.id, "kind": kind, "position": best.position, "normal": best.normal, "distance": origin.distance_to(best.position), "collider": target_name, "region": str(collider.get_meta("hit_region", "TORSO")) if kind == "TARGET" else "", "profile_id": command.get("profile_id", "")}

func _is_region(collider: Object, mask: int) -> bool:
	return collider is CollisionObject3D and collider.is_in_group("practice_target") and (collider.collision_layer & mask) != 0

func _region_precedes(a: Node, b: Node) -> bool:
	var pa := int(a.get_meta("hit_priority", 0))
	var pb := int(b.get_meta("hit_priority", 0))
	return pa > pb or (pa == pb and str(a.get_path()) < str(b.get_path()))

func _physics_process(delta: float) -> void:
	var batch := pending.duplicate()
	pending.clear()
	for command in batch:
		var duel := get_node_or_null("../DuelSession")
		if duel != null and not duel.combat_allowed():
			break
		last_result = resolve(command)
		if show_markers and last_result.kind in ["WORLD", "TARGET"]:
			_marker(last_result)
		impact_resolved.emit(last_result)
	for i in range(markers.size() - 1, -1, -1):
		markers[i].ttl -= delta
		if markers[i].ttl <= 0.0:
			markers[i].node.queue_free()
			markers.remove_at(i)

func _marker(result: Dictionary) -> void:
	if markers.size() >= MAX_MARKERS:
		markers.pop_front().node.queue_free()
	var marker := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.045
	mesh.height = 0.09
	mesh.radial_segments = 12
	mesh.rings = 6
	marker.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("f0cd82") if result.kind == "TARGET" else Color("d78b73")
	marker.material_override = mat
	marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(marker)
	marker.global_position = result.position + result.get("normal", Vector3.ZERO) * 0.045
	markers.append({"node": marker, "ttl": 1.25})

func reset() -> void:
	pending.clear()
	last_result = {}
	dropped = 0
	for marker in markers:
		marker.node.queue_free()
	markers.clear()
