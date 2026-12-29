extends RefCounted
## Swipe -> DASH intent; stop after swipe -> HOLD/AIM; release -> SHOT intent.
## Pure logic, no physics or combat side effects. Times are monotonic milliseconds.
signal state_changed(state: String)
signal action_emitted(action: Dictionary)
const NONE := -999
var dead_zone := 24.0
var hold_ms := 200
var stationary_slop := 4.0
# Set by the viewport adapter; pure fixtures default to no zone.
var cancel_zone_y := INF
var state := "IDLE"
var active_id := NONE
var origin := Vector2.ZERO
var last := Vector2.ZERO
var anchor := Vector2.ZERO
var stable_since := 0
var last_at := 0
var actions: Array[Dictionary] = []
var transitions: Array[String] = ["IDLE"]

func configure(zone: float, hold: int, slop: float = 4.0) -> void:
	dead_zone = clampf(zone, 4.0, 150.0)
	hold_ms = clampi(hold, 50, 1500)
	stationary_slop = clampf(slop, 1.0, dead_zone)

func _state(next: String) -> void:
	if state == next:
		return
	state = next
	transitions.append(next)
	state_changed.emit(next)

func _action(kind: String, delta: Vector2 = Vector2.ZERO) -> void:
	var a := {"type": kind, "dx": delta.x, "dy": delta.y, "time": last_at}
	actions.append(a)
	if actions.size() > 256:
		actions.pop_front()
	action_emitted.emit(a)

func press(id: int, point: Vector2, now: int) -> bool:
	if active_id != NONE or id == NONE:
		return false
	active_id = id
	origin = point
	last = point
	anchor = point
	stable_since = now
	last_at = now
	actions.clear()
	transitions = ["IDLE"]
	state = "IDLE"
	_state("TRACKING")
	return true

func move(id: int, point: Vector2, now: int) -> bool:
	if id != active_id or active_id == NONE:
		return false
	last_at = maxi(last_at, now)
	var delta := point - last
	var previous := last
	last = point
	# Entering the bottom zone while already focused cancels. Starting there
	# is allowed, so normal one-thumb grips do not immediately cancel.
	if state == "AIM" and previous.y < cancel_zone_y and point.y >= cancel_zone_y:
		cancel(id, last_at)
		return true
	if state == "TRACKING" and (point - origin).length() >= dead_zone:
		anchor = point
		stable_since = last_at
		_state("DASH")
		_action("DASH", point - origin)
	elif state == "DASH":
		if (point - anchor).length() > stationary_slop:
			anchor = point
			stable_since = last_at
	elif state == "AIM" and delta.length_squared() > 0.0:
		_action("AIM_DELTA", delta)
	advance(last_at)
	return true

func advance(now: int) -> void:
	if active_id == NONE:
		return
	last_at = maxi(last_at, now)
	if state == "DASH" and last_at - stable_since >= hold_ms:
		_state("HOLD")
		_state("AIM")
		_action("AIM_ENTER")

func release(id: int, point: Vector2, now: int) -> bool:
	if id != active_id or active_id == NONE:
		return false
	# A final release location counts as movement, not as stationary time.
	move(id, point, now)
	if active_id == NONE:
		return true
	if state == "AIM":
		_action("SHOT")
	_state("RELEASE")
	active_id = NONE
	return true

func cancel(id: int, now: int) -> bool:
	if id != active_id or active_id == NONE:
		return false
	last_at = maxi(last_at, now)
	_state("CANCEL")
	_action("CANCEL")
	active_id = NONE
	return true

func reset() -> void:
	active_id = NONE
	actions.clear()
	transitions = ["IDLE"]
	state = "IDLE"
	state_changed.emit(state)
