extends Node3D
## Abstract practice mannequin: independent hit volumes and presentation meshes.
const REGIONS := [
	["HEAD", "Head", Vector3(0, .53, 0), Vector3(.34, .36, .18), 3],
	["TORSO", "Torso", Vector3(0, 0, 0), Vector3(.52, .72, .18), 2],
	["LIMB", "LeftArm", Vector3(-.38, -.04, 0), Vector3(.26, .70, .18), 1],
	["LIMB", "RightArm", Vector3(.38, -.04, 0), Vector3(.26, .70, .18), 1],
	["LIMB", "LeftLeg", Vector3(-.135, -.59, 0), Vector3(.25, .52, .18), 1],
	["LIMB", "RightLeg", Vector3(.135, -.59, 0), Vector3(.25, .52, .18), 1],
]
func _ready() -> void:
	for definition in REGIONS:
		var region := Area3D.new()
		region.name = definition[1]
		region.position = definition[2]
		region.collision_layer = 4
		region.collision_mask = 0
		region.monitoring = false
		region.monitorable = false
		region.add_to_group("practice_target")
		region.set_meta("hit_region", definition[0])
		region.set_meta("hit_priority", definition[4])
		var collision := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = definition[3]
		collision.shape = box
		region.add_child(collision)
		add_child(region)
		var mesh := BoxMesh.new()
		mesh.size = definition[3] - Vector3(.015, .015, .01)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("ac864e") if definition[0] != "LIMB" else Color("635a45")
		mat.metallic = .25
		mat.roughness = .65
		mesh.material = mat
		var visual := MeshInstance3D.new()
		visual.name = "Panel"
		visual.mesh = mesh
		region.add_child(visual)
