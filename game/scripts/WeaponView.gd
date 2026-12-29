extends Node3D
## Placeholder low-poly viewmodel; entirely visual and collision-free.
@onready var rig: Node3D = get_parent().get_parent().get_parent()
var active: Resource
var model: Node3D
var recoil_remaining := 0.0
var equip_remaining := 0.0
var shots_animated := 0
var last_id := 0
const REST := Vector3(.28,-.24,-.50)

func _ready() -> void:
	apply_profile(rig.profile())
	equip_remaining = 0.0
	var router := get_node_or_null("../../../../../InputRouter")
	if router != null:
		router.shot_fired.connect(on_shot)
	Bootstrap.reset_requested.connect(reset)

func apply_profile(profile: Resource) -> void:
	if profile == null or profile == active:
		return
	active = profile
	if is_instance_valid(model):
		remove_child(model)
		model.queue_free()
	model = Node3D.new()
	model.name = "Model"
	add_child(model)
	var length := [.48,.30,.40][int(active.silhouette)] as float
	var width := [.09,.095,.135][int(active.silhouette)] as float
	_part("Frame", Vector3(width,.105,length), Vector3(0,0,-length*.32), Color("3b403a"))
	_part("Upper", Vector3(width*.83,.055,length*.94), Vector3(0,.067,-length*.32), Color("8e734b"))
	_part("Grip", Vector3(width*.80,.17,.105), Vector3(0,-.10,.075), Color("282923"))
	_part("Front", Vector3(width*.85,.068,.07), Vector3(0,.07,-length*.79), Color("565b52"))
	if active.silhouette == 0:
		_part("Optic", Vector3(.075,.05,.16), Vector3(0,.12,-.095), Color("262b28"))
	elif active.silhouette == 2:
		_part("Band",Vector3(width*1.08,.13,.045),Vector3(0,0,-length*.55),Color("b28a4c"))
	equip_remaining = active.equip_seconds
	recoil_remaining = 0.0

func _part(part_name: String, dimensions: Vector3, offset: Vector3, tint: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = .45
	mat.roughness = .62
	mesh.material = mat
	node.mesh = mesh
	node.position = offset
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.add_child(node)

func on_shot(command: Dictionary) -> void:
	var id := int(command.get("id", 0))
	if id <= last_id or active == null:
		return
	last_id = id
	shots_animated += 1
	recoil_remaining = active.recovery_seconds

func reset() -> void:
	recoil_remaining = 0.0
	equip_remaining = 0.0
	shots_animated = 0
	position = REST
	rotation = Vector3.ZERO

func rest_position() -> Vector3:
	if rig.aiming:
		return Vector3(.23,-.25,-.56) if not rig.scope_mask_visible() else Vector3(.31,-.33,-.58)
	return REST

func step_animation(delta: float) -> void:
	if active == null:
		return
	var dt := maxf(0.0, delta)
	recoil_remaining = maxf(0.0, recoil_remaining - dt)
	equip_remaining = maxf(0.0, equip_remaining - dt)
	var recoil := recoil_remaining / maxf(.001, active.recovery_seconds)
	var equip := equip_remaining / maxf(.001, active.equip_seconds)
	if rig.reduced_motion:
		recoil = 0.0
		equip = 0.0
	position = rest_position() + Vector3(0, -.11 * equip, active.recoil_distance * recoil)
	rotation = Vector3(-.07 * recoil, 0, -.06 * equip)

func _process(delta: float) -> void:
	step_animation(delta)
