extends Node3D
## Independent yaw/pitch pivots; movement directions never include pitch.
@export var sensitivity := 0.0035
@export var pitch_limit_degrees := 80.0
@onready var pitch_pivot: Node3D = $Pitch
var yaw: float = 0.0
var pitch: float = 0.0

func _ready() -> void:
	Bootstrap.reset_requested.connect(reset_look)

func look_delta(delta_pixels: Vector2) -> void:
	yaw = wrapf(yaw - delta_pixels.x * sensitivity, -PI, PI)
	var limit := deg_to_rad(pitch_limit_degrees)
	pitch = clampf(pitch - delta_pixels.y * sensitivity, -limit, limit)
	rotation.y = yaw
	pitch_pivot.rotation.x = pitch

func reset_look() -> void:
	yaw = 0.0
	pitch = 0.0
	rotation.y = 0.0
	pitch_pivot.rotation.x = 0.0

func camera_relative_direction(input: Vector2) -> Vector3:
	var flat := global_transform.basis * Vector3(input.x, 0.0, input.y)
	flat.y = 0.0
	return flat.normalized() if flat.length_squared() > 0.0 else Vector3.ZERO

func _process(delta: float) -> void:
	var axis := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if axis != Vector2.ZERO:
		look_delta(axis * delta * 380.0)
