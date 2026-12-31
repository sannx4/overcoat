extends Node3D
## Original imported low-poly viewmodel; entirely visual and collision-free.
@onready var rig: Node3D = get_parent().get_parent().get_parent()
var active: Resource
var model: Node3D
var recoil_remaining := 0.0
var equip_remaining := 0.0
var shots_animated := 0
var last_id := 0
const REST := Vector3(.155,-.19,-.54)
const ART_MODELS := [
	preload("res://assets/weapons/long_glass.glb"),
	preload("res://assets/weapons/iron_sight.glb"),
	preload("res://assets/weapons/brass_heavy.glb"),
]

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
	model = ART_MODELS[clampi(int(active.silhouette), 0, 2)].instantiate() as Node3D
	model.name = "Model"
	add_child(model)
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var prefs := get_node_or_null("../../../../../Preferences")
	if prefs != null:
		apply_cosmetics(prefs.kit)
	equip_remaining = active.equip_seconds
	recoil_remaining = 0.0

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
		return Vector3(.12,-.18,-.57) if not rig.scope_mask_visible() else Vector3(.21,-.28,-.60)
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
	var hand_sign := -1.0 if rig.preferred_hand == 1 else 1.0
	position = rest_position() * Vector3(hand_sign,1,1) + Vector3(0, -.11 * equip, active.recoil_distance * recoil)
	rotation = Vector3(-.07 * recoil, 0, -.06 * equip * hand_sign)
	if is_instance_valid(model):
		model.scale.x = hand_sign

func _process(delta: float) -> void:
	step_animation(delta)

func apply_cosmetics(kit: Dictionary) -> void:
	if not is_instance_valid(model):
		return
	var visual = preload("res://scripts/CosmeticVisual.gd")
	for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var id := str(mesh.name).to_lower()
		if "finger" in id or "palm" in id or "thumb" in id or "hand" in id:
			mesh.material_override = visual.material(Color("#241f1c"),.48) if kit.gloves == "leather" else null
		if "cuff" in id:
			mesh.material_override = visual.material(Color("#343d43"),.55) if kit.body == "slate" else null
