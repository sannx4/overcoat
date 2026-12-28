extends RefCounted
## Screen coordinates: +X right, +Y down/back; camera yaw maps to horizontal world plane.
static func solve(screen_delta: Vector2, yaw_basis: Basis, dead_zone: float, max_swipe: float, min_speed: float, max_speed: float) -> Vector3:
	if not screen_delta.is_finite():
		return Vector3.ZERO
	var length := screen_delta.length()
	var threshold := maxf(dead_zone, 0.001)
	if length < threshold:
		return Vector3.ZERO
	var local := screen_delta / length
	var direction := yaw_basis * Vector3(local.x, 0.0, local.y)
	direction.y = 0.0
	if direction.length_squared() < 0.000001:
		return Vector3.ZERO
	var magnitude := clampf((length - threshold) / maxf(max_swipe - threshold, 0.001), 0.0, 1.0)
	var upper := maxf(max_speed, 0.0)
	var lower := clampf(min_speed, 0.0, upper)
	return direction.normalized() * lerpf(lower, upper, magnitude)

static func apply_impulse(previous: Vector3, target: Vector3, carry: float, speed_cap: float) -> Vector3:
	# Preserve the vertical component; only the horizontal impulse is replaced/blended.
	var flat := Vector3(previous.x, 0.0, previous.z) * clampf(carry, 0.0, 1.0) + target
	flat.y = 0.0
	flat = flat.limit_length(maxf(speed_cap, 0.0))
	return Vector3(flat.x, previous.y, flat.z)
