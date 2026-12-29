extends SceneTree
const Visuals = preload("res://scripts/GestureVisuals.gd")
func _initialize() -> void:
	var shapes := {}
	var labels := {}
	var failures := 0
	var background := Color(.06,.08,.07)
	for state in ["AIM","CANCEL","DASH"]:
		var d := Visuals.descriptor(state)
		shapes[d.shape] = true
		labels[d.label] = true
		var a: Color = d.color.srgb_to_linear()
		var b := background.srgb_to_linear()
		var ratio := (a.get_luminance()+.05)/(b.get_luminance()+.05)
		if ratio < 4.5:
			failures += 1
	if shapes.size() != 3 or labels.size() != 3:
		failures += 1
	print("Gesture legibility (distinct grayscale shapes/labels, dark-background contrast): ", failures, " failures")
	quit(1 if failures else 0)
