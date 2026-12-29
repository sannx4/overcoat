extends RefCounted
const PROFILES := [
	preload("res://resources/focus/long_glass.tres"),
	preload("res://resources/focus/iron_sight.tres"),
	preload("res://resources/focus/brass_heavy.tres"),
]
static func by_id(id: String) -> Resource:
	for p in PROFILES:
		if p.profile_id == id:
			return p
	return null
