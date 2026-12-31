extends Node
## Version-tolerant local profile. No cosmetic value enters damage or physics.
const DEFAULT_PATH = "user://overcoat-loadout.cfg"
const OPTIONS = {
	"headgear": ["none", "felt_hat"],
	"body": ["pinstripe", "slate"],
	"gloves": ["bare", "leather"],
	"coat": ["none", "charcoal"],
}
var profile_path := DEFAULT_PATH
var kit := {"headgear":"none","body":"pinstripe","gloves":"bare","coat":"none"}
var hand := 0
var swipe := 24.0
var hold_ms := 200
var sensitivity := .0035
var haptics := false
signal changed

func isolated() -> bool:
	return profile_path == DEFAULT_PATH and OS.get_cmdline_user_args().has("--isolated-profile")

func _ready() -> void:
	load_profile()
	changed.connect(apply_controls)
	apply_controls()

func apply_controls() -> void:
	var router = get_node("../InputRouter")
	var rig = get_node("../Player/CameraRig")
	rig.preferred_hand = hand
	rig.sensitivity = sensitivity
	rig.scoped_sensitivity = sensitivity * (.0018 / .0035)
	router.dead_zone = swipe
	router.hold_ms = hold_ms
	router.machine.configure(swipe,hold_ms,router.stationary_slop)

func load_profile() -> void:
	var c := ConfigFile.new()
	if not isolated() and c.load(profile_path) == OK:
		for key in OPTIONS:
			var value := str(c.get_value("cosmetics", key, OPTIONS[key][0]))
			kit[key] = value if value in OPTIONS[key] else OPTIONS[key][0]
		hand = clampi(int(c.get_value("controls","hand",0)),0,1)
		swipe = clampf(float(c.get_value("controls","swipe",24.0)),12.0,90.0)
		hold_ms = clampi(int(c.get_value("controls","hold_ms",200)),100,650)
		sensitivity = clampf(float(c.get_value("controls","sensitivity",.0035)),.001,.008)
		haptics = bool(c.get_value("controls","haptics",false))
	changed.emit()

func save_profile() -> void:
	if isolated():
		return
	var c := ConfigFile.new()
	c.load(profile_path)
	for key in kit:
		c.set_value("cosmetics",key,kit[key])
	for key in ["hand","swipe","hold_ms","sensitivity","haptics"]:
		c.set_value("controls",key,get(key))
	if c.save(profile_path) != OK:
		push_warning("Could not save preferences")

func equip(slot: String, id: String) -> bool:
	if not OPTIONS.has(slot):
		return false
	var valid: bool = id in OPTIONS[slot]
	kit[slot] = id if valid else OPTIONS[slot][0]
	commit()
	return valid

func cycle(slot: String) -> void:
	if OPTIONS.has(slot):
		var items: Array = OPTIONS[slot]
		equip(slot,items[(items.find(kit[slot])+1)%items.size()])

func calibrate(length_px: float, timing: int, gain: float) -> void:
	if not is_finite(length_px) or not is_finite(gain):
		return
	swipe = clampf(length_px,12,90)
	hold_ms = clampi(timing,100,650)
	sensitivity = clampf(gain,.001,.008)
	commit()

func reset_calibration() -> void:
	calibrate(24,200,.0035)

func commit() -> void:
	save_profile()
	changed.emit()

func pulse() -> void:
	if haptics and (OS.has_feature("android") or OS.has_feature("ios")):
		Input.vibrate_handheld(24)
