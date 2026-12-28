extends RefCounted
## Pure collision math: only near-vertical surfaces qualify; floors/ceilings and
## grazing/away-facing vectors cannot produce a kick.
static func horizontal_normal(normal: Vector3) -> Vector3:
	if not normal.is_finite() or normal.is_zero_approx():
		return Vector3.ZERO
	normal = normal.normalized()
	if absf(normal.y) > 0.20:
		return Vector3.ZERO
	var flat := Vector3(normal.x, 0, normal.z)
	return flat.normalized() if not flat.is_zero_approx() else Vector3.ZERO

static func reflected_velocity(incoming: Vector3, normal: Vector3, retention: float, speed_cap: float, minimum_approach: float) -> Vector3:
	var flat_normal := horizontal_normal(normal)
	var planar := Vector3(incoming.x, 0, incoming.z)
	if flat_normal.is_zero_approx() or not planar.is_finite() or -planar.dot(flat_normal) < maxf(minimum_approach, 0.001):
		return Vector3.ZERO
	return (planar.bounce(flat_normal) * clampf(retention, 0.0, 1.0)).limit_length(maxf(speed_cap, 0.0))

static func blocked_corner(candidate: Vector3, contacts: Array[Vector3]) -> bool:
	var normal := horizontal_normal(candidate)
	if normal.is_zero_approx():
		return true
	for contact: Vector3 in contacts:
		var other := horizontal_normal(contact)
		if not other.is_zero_approx() and normal.dot(other) < 0.94:
			return true
	return false
