extends CharacterBody3D
## Day 003: collision + gravity only. Dash movement is intentionally Day 007.
@export var gravity: float = 18.0
@export var max_fall_speed: float = 25.0
var spawn_position: Vector3

func _ready() -> void:
	spawn_position = global_position
	Bootstrap.reset_requested.connect(reset_to_spawn)
	floor_snap_length = 0.15
	floor_max_angle = deg_to_rad(45.0)

func _physics_process(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if not is_on_floor():
		velocity.y = maxf(velocity.y - gravity * delta, -max_fall_speed)
	else:
		velocity.y = 0.0
	move_and_slide()
	if global_position.y < -10.0:
		reset_to_spawn()

func reset_to_spawn() -> void:
	velocity = Vector3.ZERO
	global_position = spawn_position
