extends RefCounted
## Add-on meshes, exclusively presentation; the rig and hit regions stay unchanged.
static func material(color: Color, rough := .8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	return m

static func part(parent: Node3D, mesh: Mesh, at: Vector3, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.position = at
	parent.add_child(n)
	return n

static func apply(hero: Node3D, kit: Dictionary) -> void:
	var old := hero.get_node_or_null("CosmeticKit")
	if old != null:
		hero.remove_child(old)
		old.queue_free()
	var kit_root := Node3D.new()
	kit_root.name = "CosmeticKit"
	hero.add_child(kit_root)
	for mesh: MeshInstance3D in hero.find_children("*","MeshInstance3D",true,false):
		if kit_root.is_ancestor_of(mesh):
			continue
		var id := str(mesh.name).to_lower()
		if "shirt" in id or "sleeve" in id or "lapel" in id or "cuff" in id:
			mesh.material_override = material(Color("#343d43"),.55) if kit.body == "slate" else null
		if "finger" in id or "palm" in id or "thumb" in id:
			mesh.material_override = material(Color("#241f1c"),.48) if kit.gloves == "leather" else null
	if kit.headgear == "felt_hat":
		var brim := CylinderMesh.new()
		brim.top_radius = .235
		brim.bottom_radius = .235
		brim.height = .025
		brim.radial_segments = 12
		part(kit_root,brim,Vector3(0,1.84,0),material(Color("#2d2827")))
		var crown := CylinderMesh.new()
		crown.top_radius = .13
		crown.bottom_radius = .16
		crown.height = .15
		crown.radial_segments = 10
		part(kit_root,crown,Vector3(0,1.92,0),material(Color("#39302d")))
	if kit.coat == "charcoal":
		# Open-front folded overcoat panels; intentionally leave shirt visible.
		var mat := material(Color("#232729"))
		for x in [-.16,.16]:
			var panel := BoxMesh.new()
			panel.size = Vector3(.23,.69,.045)
			part(kit_root,panel,Vector3(x,.99,-.14),mat)
			var tail := BoxMesh.new()
			tail.size = Vector3(.23,.52,.045)
			part(kit_root,tail,Vector3(x,.56,-.14),mat)
