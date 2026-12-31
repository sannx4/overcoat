extends Node3D
## The collision shells remain unchanged. Original visual-only industrial modules.
var palette: Dictionary = {}
var batches: Dictionary = {}
@export var wet_ground := true

func mat(id: String, color: Color, metal: float, rough: float, tiled := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = rough
	if tiled:
		m.albedo_texture = load("res://assets/arena/"+id+".png")
		m.roughness_texture = load("res://assets/arena/"+id+"_rough.png")
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3(.65,.65,.65)
	palette[id] = m
	return m

func box(id: String, at: Vector3, size: Vector3, angle := 0.0) -> void:
	if not batches.has(id):
		batches[id] = []
	var basis := Basis(Vector3.UP,angle).scaled_local(size)
	batches[id].append(Transform3D(basis,at))

func flush() -> void:
	for id in batches:
		var mesh: Mesh
		if id == "water":
			mesh = puddle_mesh()
		else:
			var cube := BoxMesh.new()
			cube.size = Vector3.ONE
			cube.material = palette[id]
			mesh = cube
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = batches[id].size()
		for i in range(mm.instance_count):
			mm.set_instance_transform(i,batches[id][i])
		var n := MultiMeshInstance3D.new()
		n.name = "Dressing_"+id
		n.multimesh = mm
		add_child(n)

func light(at: Vector3, color: Color, energy: float, radius: float, shadows := false) -> void:
	var l := OmniLight3D.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	l.shadow_enabled = shadows
	add_child(l)
	l.position = at

func _ready() -> void:
	var arena := get_parent()
	mat("brick",Color.WHITE,0,.92,true)
	mat("paving",Color.WHITE,.08,.85,true)
	mat("steel",Color.WHITE,.58,.72,true)
	mat("timber",Color.WHITE,.0,.9,true)
	mat("stone",Color.WHITE,0,.95,true)
	mat("dark",Color("#151d21"),.2,.82)
	mat("rust",Color("#594034"),.2,.8)
	mat("glass",Color("#344751"),.6,.26)
	var amber := mat("lamp",Color("#f4c17d"),0,.42)
	amber.emission_enabled = true
	amber.emission = Color("#e7a557")
	amber.emission_energy_multiplier = 1.8
	mat("water",Color("#30393b"),.5,.18)
	# Replace only existing mesh visuals: all collision shapes are unchanged.
	for id in ["Ground","RearWall","FrontWall","LeftWall","RightWall","CrateA","CrateB","KickTrainingWall"]:
		var node := arena.get_node(id)
		var surface := node.get_node("Mesh") as MeshInstance3D
		surface.material_override = palette["paving" if id=="Ground" else "timber" if id.begins_with("Crate") else "steel" if id=="KickTrainingWall" else "brick"]
	# Mask original generic dressing except its validated brass edges.
	for id in ["PavingSeams","RailInlays","WallFrames"]:
		arena.get_node("PracticeDressing/"+id).hide()
	# Side walls: plinths and framing within their tested shell (no collision changes).
	for side in [-1,1]:
		var x: float = side*11.58
		box("stone",Vector3(x,0.48,.6),Vector3(.22,.96,28.2))
		box("steel",Vector3(x,5.75,.6),Vector3(.23,.24,28.2))
		for z in [-10.5,-5.5,-.5,4.5,9.5]:
			box("steel",Vector3(x,3,z),Vector3(.21,6,.36))
			box("stone",Vector3(x,1.95,z+2.4),Vector3(.17,3.9,2.8))
			box("dark",Vector3(x-side*.10,2.01,z+2.4),Vector3(.11,3.52,2.4))
			for j in range(9):
				box("steel",Vector3(x-side*.15,.5+j*.35,z+2.4),Vector3(.04,.043,2.4))
			box("rust",Vector3(x-side*.06,3.85,z+2.4),Vector3(.22,.14,2.8))
			# High, shuttered industrial windows.
			for k in [-.54,.54]:
				box("glass",Vector3(x-side*.04,4.9,z+2.4+k),Vector3(.13,1.15,.93))
			box("steel",Vector3(x-side*.12,4.9,z+2.4),Vector3(.07,1.3,.09))
			box("steel",Vector3(x-side*.12,4.9,z+2.4),Vector3(.07,.08,2.17))
	# Near-end and far-end walls, oversized shutter doors and bridge shadow.
	for end in [-13.0,14.2]:
		var face := 1.0 if end < 0 else -1.0
		var z: float = end+face*.19
		box("steel",Vector3(0,2.3,z),Vector3(5.7,4.5,.035))
		for k in range(14):
			box("dark",Vector3(0,.25+k*.3,z+face*.025),Vector3(5.65,.035,.025))
		for x in [-3.05,3.05]:
			box("stone",Vector3(x,2.4,z),Vector3(.38,4.8,.07))
		box("stone",Vector3(0,4.76,z),Vector3(6.5,.35,.15))
		for x in [-9,-6,6,9]:
			box("glass",Vector3(x,4.2,z),Vector3(1.8,2.1,.04))
			for off in [-.6,0,.6]:
				box("steel",Vector3(x+off,4.2,z+face*.035),Vector3(.07,2.1,.07))
			for yy in [3.6,4.2,4.8]:
				box("steel",Vector3(x,yy,z+face*.035),Vector3(1.8,.07,.07))
	# Tall furnace bay, cable conduits, numbers stencilled on steel.
	for x in [-4.5,4.5]:
		box("rust",Vector3(x,3.15,-12.79),Vector3(.10,5.6,.11))
		box("dark",Vector3(x,5.4,-12.72),Vector3(.65,.12,.16))
	for x in [-1.7,1.7]:
		box("steel",Vector3(x,4.2,-12.77),Vector3(.08,.8,.08))
		box("dark",Vector3(x,4.75,-12.71),Vector3(.6,.12,.18))
	# A distant lamp above the shutter creates a motivated central halo.
	box("lamp",Vector3(0,4.55,-12.65),Vector3(.65,.10,.12))
	light(Vector3(0,4.2,-12.25),Color("#efb578"),1.6,6.3,true)
	halo(Vector3(0,4.55,-12.57),2.0)
	var sign := Label3D.new()
	sign.text = "F O U N D R Y   /   0 6"
	sign.font_size = 42
	sign.pixel_size = .008
	sign.modulate = Color("#b5a08a")
	sign.outline_size = 0
	sign.position = Vector3(0,5.14,-12.74)
	add_child(sign)
	# Architecture extending past the existing boundary: the distant factory.
	for x in [-16.0,-10.0,-4.0,4.0,10.0,16.0]:
		var h := 8.0+absf(x)*.16
		box("brick",Vector3(x,h*.5,-17.0),Vector3(5.6,h,5))
		box("dark",Vector3(x,h,-17),Vector3(5.8,.22,5.2))
		for y in [5.8,7.1]:
			box("glass",Vector3(x,y,-14.48),Vector3(2.5,.82,.045))
			for col in [-.85,0,.85]:
				box("steel",Vector3(x+col,y,-14.40),Vector3(.07,.87,.07))
	for x in [-10,8]:
		box("brick",Vector3(x,9.5,-23),Vector3(2.2,19,2.2))
		box("steel",Vector3(x,18.9,-23),Vector3(2.5,.36,2.5))
	for side in [-1,1]:
		box("rust",Vector3(side*11.48,3.63,.6),Vector3(.10,.14,27.8))
		for z in [-9,-3,3,9]:
			box("steel",Vector3(side*11.44,3.63,z),Vector3(.18,.25,.16))
	for z in [-11.8,-1.5,8.8]:
		box("steel",Vector3(0,5.85,z),Vector3(23.4,.34,.42))
		for x in [-9,-6,-3,0,3,6,9]:
			box("dark",Vector3(x,5.6,z),Vector3(.16,.35,.3))
	# Covers: timber slats with steel edge reinforcement, all inside cover bounds.
	for name in ["CrateA","CrateB"]:
		var center: Vector3 = arena.get_node(name).position
		for side in [-1,1]:
			for x in [-.82,.82]:
				box("steel",center+Vector3(x,0,side*.998),Vector3(.12,2.16,.026))
			for y in [-.91,.91]:
				box("steel",center+Vector3(0,y,side*.998),Vector3(1.98,.11,.026))
			for k in range(5):
				box("dark",center+Vector3(-.8+k*.4,0,side*.999),Vector3(.018,1.92,.025))
			for z in [-.84,.84]:
				box("steel",center+Vector3(side*.998,0,z),Vector3(.026,2.14,.12))
			for y in [-.91,.91]:
				box("steel",center+Vector3(side*.998,y,0),Vector3(.026,.1,1.99))
	# Central rail inlays and sleepers sit flush to the tested floor.
	for x in [-.86,.86]:
		box("steel",Vector3(x,.006,0),Vector3(.065,.012,26.0))
	for z in range(-12,13):
		box("dark",Vector3(0,.002,z),Vector3(2.05,.005,.075))
	# Sparse puddles (roughness variation, no colliders; optional).
	if wet_ground:
		for v in [Vector3(1.8,.009,1.2),Vector3(-1.7,.009,-2.5),Vector3(2.0,.009,-9.4),Vector3(-4.5,.009,3.3)]:
			box("water",v,Vector3(1.8,.006,2.3),.2)
	# Practical lamps create patches rather than uniformly bright debug lighting.
	for v in [Vector3(-4.0,4.5,-3.0),Vector3(4.0,4.4,-9.5),Vector3(3.8,4.5,5.0),Vector3(-4.4,4.5,10.4)]:
		box("dark",v+Vector3(0,.15,0),Vector3(.55,.16,.55))
		box("lamp",v,Vector3(.35,.15,.35))
		box("steel",v+Vector3(0,.85,0),Vector3(.065,1.55,.065))
		halo(v,1.75)
		light(v+Vector3(0,-.25,0),Color("#ffb86d"),1.7,7.5,true)
	# A strong amber pool behind the actor and a pale cold backlight.
	light(Vector3(0,3.5,-10.6),Color("#8bb5c6"),1.1,10.5)
	light(Vector3(-2,2.6,-4),Color("#f4ba81"),0.5,5.5)
	flush()
	add_haze()
	var env: Environment = arena.get_node("WorldEnvironment").environment.duplicate()
	arena.get_node("WorldEnvironment").environment = env
	env.background_color = Color("#172027")
	env.ambient_light_color = Color("#677b86")
	env.ambient_light_energy = .16
	env.fog_enabled = true
	env.fog_light_color = Color("#273239")
	env.fog_density = .028
	env.fog_sky_affect = .35
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = .85
	arena.get_node("KeyLight").light_energy = .12
	arena.get_node("KeyLight").light_color = Color("#aabac5")
	arena.get_node("HeroAmberKey").light_energy = .60
	arena.get_node("HeroSlateRim").light_energy = .42
	# Glossy puddles receive local highlights in Compatibility. Optional real
	# reflection and volumetric fog are enabled only on supported Forward+.
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		env.glow_enabled = true
		env.glow_intensity = .25
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = .025
		if wet_ground:
			var probe := ReflectionProbe.new()
			probe.size = Vector3(20,6,23)
			probe.position = Vector3(0,2,0)
			probe.intensity = .45
			add_child(probe)

func add_haze() -> void:
	var shader := preload("res://shaders/foundry_haze.gdshader")
	for pair in [[Vector3(-3.7,2.3,-11.7),Color("#bd9469")],[Vector3(4.0,2.1,-10.9),Color("#8fa9b5")]]:
		var plane := QuadMesh.new()
		plane.size = Vector2(5.2,4.5)
		var material := ShaderMaterial.new()
		material.shader = shader
		material.set_shader_parameter("tint",pair[1])
		var card := MeshInstance3D.new()
		card.mesh = plane
		card.material_override = material
		card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(card)
		card.position = pair[0]

func puddle_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(palette["water"])
	var outline: Array[Vector3] = []
	for i in range(21):
		var t := TAU*i/21.0
		var r := .5*(.86+.12*sin(t*3)+.06*cos(t*7))
		outline.append(Vector3(cos(t)*r,0,sin(t)*r))
	for i in range(outline.size()):
		for v in [Vector3.ZERO,outline[(i+1)%outline.size()],outline[i]]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(v.x+.5,v.z+.5))
			st.add_vertex(v)
	return st.commit()

func halo(at: Vector3, width: float) -> void:
	var sprite := Sprite3D.new()
	sprite.texture = preload("res://assets/arena/lamp_halo.png")
	sprite.pixel_size = width/128.0
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded = false
	sprite.modulate = Color(1,1,1,.75)
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sprite)
	sprite.position = at
