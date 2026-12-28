extends RefCounted
## Pointer ownership and bounded, monotonic trace (positions in viewport pixels).
const NO_POINTER := -999
const MOUSE_POINTER := -1
const MAX_SAMPLES := 256
var active_id := NO_POINTER
var samples: Array[Dictionary] = []
var origin := Vector2.ZERO
var position := Vector2.ZERO
var started_at := 0
var last_at := 0

func _record(phase: String, id: int, point: Vector2, now: int) -> void:
	last_at = maxi(last_at, now)
	position = point
	samples.append({"phase": phase, "id": id, "position": point, "time": last_at, "displacement": point - origin})
	if samples.size() > MAX_SAMPLES:
		samples.pop_front()

func begin(id: int, point: Vector2, now: int) -> bool:
	if active_id != NO_POINTER or id == NO_POINTER:
		return false
	active_id = id
	origin = point
	started_at = now
	last_at = now
	samples.clear()
	_record("down", id, point, now)
	return true

func move(id: int, point: Vector2, now: int) -> bool:
	if id != active_id or active_id == NO_POINTER:
		return false
	_record("move", id, point, now)
	return true

func end(id: int, point: Vector2, now: int) -> bool:
	if id != active_id or active_id == NO_POINTER:
		return false
	_record("up", id, point, now)
	active_id = NO_POINTER
	return true

func cancel(id: int, now: int) -> bool:
	if id != active_id or active_id == NO_POINTER:
		return false
	_record("cancel", id, position, now)
	active_id = NO_POINTER
	return true
