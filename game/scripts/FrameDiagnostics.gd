extends RefCounted
## Read-only snapshot. Gameplay and camera transform are never modified.
static func snapshot(body: Node3D, rig: Node3D) -> Dictionary:
	return {
		"body_yaw": body.rotation.y,
		"body_pitch": body.rotation.x,
		"view_yaw": rig.yaw,
		"view_pitch": rig.pitch,
		"visual_bank": rig.bank,
		"aim": rig.aim_direction(),
		"travel_forward": rig.camera_relative_direction(Vector2.UP)
	}

static func diagram(data: Dictionary) -> Dictionary:
	# A plan view: forward is up; positive X is right.
	var travel: Vector3 = data.travel_forward
	var body_yaw: float = data.body_yaw
	return {
		"body": Vector2(-sin(body_yaw), -cos(body_yaw)),
		"camera": Vector2(travel.x, travel.z),
		"pitch": Vector2(cos(data.view_pitch), -sin(data.view_pitch))
	}
