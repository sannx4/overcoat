extends SceneTree
const Visuals = preload("res://scripts/GestureVisuals.gd")
func _initialize() -> void:
	var failures := 0
	if Visuals.pip_states(2,2) != [true,true] or Visuals.pip_states(1,2) != [true,false] or Visuals.pip_states(0,2) != [false,false]:
		failures += 1
	if Visuals.pip_states(1,0) != [] or Visuals.pip_states(99,4) != [true,true,true,true]:
		failures += 1
	print("Redirect pips (full, partial, empty, zero capacity, capped): ",failures," failures")
	quit(1 if failures else 0)
