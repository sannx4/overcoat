extends NavigationRegion3D
## Runtime-bake from the proven physical arena, never decorative meshes.
func bake_arena(arena: Node3D) -> void:
	var nav := NavigationMesh.new()
	nav.cell_size = .25
	nav.cell_height = .25
	nav.agent_radius = .5
	nav.agent_height = 2.0
	nav.agent_max_climb = .25
	nav.filter_walkable_low_height_spans = true
	nav.filter_ledge_spans = true
	nav.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav.geometry_collision_mask = 1
	var src := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nav,src,arena)
	NavigationServer3D.bake_from_source_geometry_data(nav,src)
	navigation_mesh = nav
