extends Node3D
## Lightweight, deterministic presentation pass. Visual-only multimeshes;
## no changes to collision, aim, or movement.
@export var enabled := true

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
	var kick_trim: Array[Vector3] = [Vector3(-3.595, 1.6, 3.34), Vector3(-3.595, 1.6, 7.66)]
	_batch("KickTrim", Vector3(0.035, 3.15, 0.08), Color("b48b51"), kick_trim, 0.5)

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
