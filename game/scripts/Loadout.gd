extends Node
## Selected fictional weapon ID persists independently of round state.
const DEFAULT_PATH := "user://overcoat-loadout.cfg"
signal selection_changed(profile: Resource)
@export var profile_path := DEFAULT_PATH
var selected_index := 0
@onready var rig: Node3D = $"../Player/CameraRig"
@onready var view: Node3D = rig.get_node("Pitch/Camera3D/ViewModelRoot")
@onready var router: Node = $"../InputRouter"

func _ready() -> void:
	var index := 0
	if not _isolated():
		var config := ConfigFile.new()
		if config.load(profile_path) == OK:
			var stored := str(config.get_value("loadout", "selected_id", ""))
			for i in range(rig.focus_profiles.size()):
				if rig.focus_profiles[i].profile_id == stored:
					index = i
					break
	apply_index(index, false)

func _isolated() -> bool:
	return profile_path == DEFAULT_PATH and OS.get_cmdline_user_args().has("--isolated-profile")

func selected() -> Resource:
	return rig.focus_profiles[selected_index]

func cycle() -> bool:
	return apply_index((selected_index + 1) % rig.focus_profiles.size())

func apply_index(index: int, persist := true) -> bool:
	if router.recorder.active_id != router.recorder.NO_POINTER or not rig.set_profile(index):
		return false
	selected_index = index
	var profile := selected()
	router.shot_gate.cooldown_ms = profile.cooldown_ms
	view.apply_profile(profile)
	selection_changed.emit(profile)
	if persist and not _isolated():
		var config := ConfigFile.new()
		# Preserve other future user preferences already in this file.
		config.load(profile_path)
		config.set_value("loadout", "selected_id", profile.profile_id)
		if config.save(profile_path) != OK:
			push_warning("Could not save OVERCOAT loadout.")
	return true
