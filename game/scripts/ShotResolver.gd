extends Node3D
## Local practice ray queries. Never changes health or gameplay outcomes.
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
	var origin: Vector3 = command.origin
	var direction: Vector3 = command.direction
	if not origin.is_finite() or not direction.is_finite() or direction.length_squared() < 0.000001:
		return {"id": command.id, "kind": "INVALID", "position": origin, "distance": 0.0, "collider": ""}
	var endpoint := origin + direction.normalized() * max_distance
	var query := PhysicsRayQueryParameters3D.create(origin, endpoint, WORLD_MASK | TARGET_MASK, _exclusions())
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return {"id": command.id, "kind": "MISS", "position": endpoint, "distance": max_distance, "collider": ""}
	var collider: Object = hit.collider
	var kind := "WORLD"
	if collider is CollisionObject3D and collider.is_in_group("practice_target") and (collider.collision_layer & TARGET_MASK) != 0:
		kind = "TARGET"
	return {"id": command.id, "kind": kind, "position": hit.position, "normal": hit.normal, "distance": origin.distance_to(hit.position), "collider": str(collider.name) if collider is Node else ""}

func _physics_process(delta: float) -> void:
	var batch := pending.duplicate()
	pending.clear()
	for command in batch:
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
