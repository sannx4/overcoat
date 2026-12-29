extends Node3D
## Non-interactive calibration props only. Dimensions are read from Player.tscn.
const PLAYER := preload("res://scenes/Player.tscn")
const DOOR_HEIGHT := 2.10
const DOOR_WIDTH := 1.05
const DOOR_X := -0.78
const CAPSULE_X := 0.84
var capsule_height: float
var capsule_radius: float
var eye_height: float

func _ready() -> void:
	var sample := PLAYER.instantiate()
	var shape := sample.get_node("CollisionShape3D").shape as CapsuleShape3D
	capsule_height = shape.height
	capsule_radius = shape.radius
	eye_height = capsule_height * 0.5 + sample.get_node("CameraRig").position.y
	sample.free()
	# Frame opening, from the floor to the underside of the lintel.
	for sign_x in [-1.0, 1.0]:
		box("DoorPost", Vector3(DOOR_X + sign_x * (DOOR_WIDTH * 0.5 + 0.035), DOOR_HEIGHT * 0.5, 0), Vector3(0.07, DOOR_HEIGHT, 0.12), Color("#9e8054"))
	box("Lintel", Vector3(DOOR_X, DOOR_HEIGHT + 0.035, 0), Vector3(DOOR_WIDTH + 0.14, 0.07, 0.12), Color("#9e8054"))
	var capsule := CapsuleMesh.new()
	capsule.radius = capsule_radius
	capsule.height = capsule_height
	var reference := MeshInstance3D.new()
	reference.name = "CapsuleReference"
	reference.mesh = capsule
	reference.position = Vector3(CAPSULE_X, capsule_height * 0.5, 0)
	reference.material_override = material(Color("#668d83"))
	add_child(reference)
	box("EyeLine", Vector3(CAPSULE_X, eye_height, capsule_radius + 0.025), Vector3(capsule_radius * 2.0 + 0.25, 0.018, 0.035), Color("#ead3a2"), true)
	label_at("DoorLabel", "DOOR  %.2f m" % DOOR_HEIGHT, Vector3(DOOR_X, DOOR_HEIGHT + 0.26, 0.10))
	label_at("CapsuleLabel", "CAPSULE  %.2f m" % capsule_height, Vector3(CAPSULE_X, capsule_height + 0.24, 0.1))
	label_at("EyeLabel", "EYE  %.2f m" % eye_height, Vector3(CAPSULE_X, eye_height - 0.18, capsule_radius + 0.06))
	label_at("WidthLabel", "%.2f m OPENING" % DOOR_WIDTH, Vector3(DOOR_X, 0.17, 0.1))

func material(color: Color, unshaded := false) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.8
	if unshaded:
		result.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return result

func box(node_name: String, position_value: Vector3, dimensions: Vector3, color: Color, unshaded := false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.position = position_value
	node.material_override = material(color, unshaded)
	add_child(node, true)

func label_at(node_name: String, text_value: String, position_value: Vector3) -> void:
	var node := Label3D.new()
	node.name = node_name
	node.text = text_value
	node.position = position_value
	node.pixel_size = 0.0022
	node.font_size = 48
	node.outline_size = 8
	node.modulate = Color("#eee8d7")
	add_child(node)
