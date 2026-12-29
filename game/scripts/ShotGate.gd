extends RefCounted
## A local command gate, not a weapon simulation or damage model.
var cooldown_ms := 350
var armed := false
var last_shot_at := -1
var last_shot_cooldown_ms := 0
var next_id := 1
var accepted := 0
var rejected := 0
var status := "READY"

func arm() -> void:
	armed = true
	status = "AIMING"

func disarm() -> void:
	armed = false

func release(now: int, origin: Vector3, direction: Vector3, profile_id: String) -> Dictionary:
	if not armed:
		return {}
	armed = false
	if now < 0 or (last_shot_at >= 0 and now - last_shot_at < last_shot_cooldown_ms):
		rejected += 1
		status = "COOLDOWN"
		return {}
	if not origin.is_finite() or not direction.is_finite() or direction.length_squared() < 0.000001:
		rejected += 1
		status = "INVALID_AIM"
		return {}
	var command := {"id": next_id, "time_ms": now, "origin": origin, "direction": direction.normalized(), "profile_id": profile_id}
	next_id += 1
	last_shot_at = now
	# Preserve the accepted shot recovery even if a different loadout is selected.
	last_shot_cooldown_ms = cooldown_ms
	accepted += 1
	status = "FIRED"
	return command

func reset() -> void:
	# Preserve IDs for the lifetime of this gate, even after a practice reset.
	armed = false
	last_shot_at = -1
	last_shot_cooldown_ms = 0
	accepted = 0
	rejected = 0
	status = "READY"
