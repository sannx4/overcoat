extends Node3D
## Lightweight, deterministic presentation pass. Visual-only multimeshes;
## no changes to collision, aim, or movement.
@export var enabled := true
var marked_kick_surfaces: Array[NodePath] = []

func _ready() -> void:
	if not enabled:
		return
	var seam_points: Array[Vector3] = []
	for z in range(-12, 14):
		seam_points.append(Vector3(0, 0.005, float(z)))
	_batch("PavingSeams", Vector3(23.5, 0.008, 0.018), Color("353b35"), seam_points, 0.0)
	var rails: Array[Vector3] = [Vector3(-0.65, 0.012, 0), Vector3(0.65, 0.012, 0)]
	_batch("RailInlays", Vector3(0.038, 0.015, 25), Color("635a43"), rails, 0.55)
	var wall_frames: Array[Vector3] = []
	for x in [-11.55, 11.55]:
		for z in [-11, -7, -3, 1, 5, 9, 13]:
			wall_frames.append(Vector3(x, 2.8, z))
	_batch("WallFrames", Vector3(0.07, 5.4, 0.18), Color("333a34"), wall_frames, 0.2)
	refresh_kick_trim()

func refresh_kick_trim() -> void:
	var old := get_node_or_null("KickTrim")
	if old != null:
		remove_child(old)
		old.queue_free()
	marked_kick_surfaces.clear()
	var transforms: Array[Transform3D] = []
	for body in get_tree().get_nodes_in_group("wall_kick"):
		if not body is StaticBody3D or not get_parent().is_ancestor_of(body):
			continue
		for child in body.get_children():
			if not child is CollisionShape3D or child.disabled or not child.shape is BoxShape3D:
				continue
			var dimensions: Vector3 = child.shape.size
			if dimensions.y < .5:
				continue
			var thin_x := dimensions.x < dimensions.z
			var span := dimensions.z if thin_x else dimensions.x
			var thickness := dimensions.x if thin_x else dimensions.z
			if span < .3 or thickness >= span:
				continue
			var toward: Vector3 = child.to_local(global_position)
			var face := 1.0 if (toward.x if thin_x else toward.z) >= 0.0 else -1.0
			marked_kick_surfaces.append(body.get_path())
			for side in [-1.0,1.0]:
				var edge: float = side * (span * .5 - .07)
				var offset := face * (thickness * .5 + .019)
				var local := Vector3(offset,0,edge) if thin_x else Vector3(edge,0,offset)
				var size := Vector3(.035,dimensions.y-.10,.08) if thin_x else Vector3(.08,dimensions.y-.10,.035)
				var transform := Transform3D(Basis.from_scale(size),local)
				transforms.append(global_transform.affine_inverse() * child.global_transform * transform)
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("b48b51")
	mat.metallic = .5
	mat.roughness = .58
	mesh.material = mat
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.mesh = mesh
	instances.instance_count = transforms.size()
	for i in range(transforms.size()):
		instances.set_instance_transform(i,transforms[i])
	var trim := MultiMeshInstance3D.new()
	trim.name = "KickTrim"
	trim.multimesh = instances
	trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trim)

func _batch(batch_name: String, dimensions: Vector3, color: Color, points: Array[Vector3], metallic: float) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.7
	mesh.material = material
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.mesh = mesh
	instances.instance_count = points.size()
	for i in range(points.size()):
		instances.set_instance_transform(i, Transform3D(Basis.IDENTITY, points[i]))
	var node := MultiMeshInstance3D.new()
	node.name = batch_name
	node.multimesh = instances
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
