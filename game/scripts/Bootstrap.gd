extends Node
## Application-wide timing, explicit boot and reset signals. Render and physics loops remain separate.
signal reset_requested
signal cancel_requested
var render_frames: int = 0
var physics_ticks: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta: float) -> void:
	render_frames += 1

func _physics_process(_delta: float) -> void:
	physics_ticks += 1

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_reset") and not event.is_echo():
		reset_requested.emit()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("gesture_cancel") and not event.is_echo():
		cancel_requested.emit()
		get_viewport().set_input_as_handled()
