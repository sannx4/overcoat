extends Node
## Both practice targets are alternative surfaces for one local training round.
## One accepted impact ID can modify health at most once.
const Catalog = preload("res://scripts/WeaponCatalog.gd")
signal health_changed(current: int, maximum: int)
signal timer_changed(seconds: int)
signal status_changed(status: String)
signal result_event(result: Dictionary)
@export_range(1, 1000) var max_health := 100
@export_range(1.0, 300.0) var duration_seconds := 60.0
var health := 100
var remaining := 60.0
var seconds_left := 60
var status := "ACTIVE"
var last_processed_id := 0
var last_event: Dictionary = {}

func _ready() -> void:
	get_node("../ShotResolver").impact_resolved.connect(apply_impact)
	Bootstrap.reset_requested.connect(reset)
	reset()

func reset() -> void:
	health = max_health
	remaining = duration_seconds
	seconds_left = ceili(remaining)
	status = "ACTIVE"
	last_event = {}
	health_changed.emit(health, max_health)
	timer_changed.emit(seconds_left)
	status_changed.emit(status)

func _physics_process(delta: float) -> void:
	step_clock(delta)

func step_clock(delta: float) -> void:
	if status != "ACTIVE":
		return
	remaining = maxf(0.0, remaining - maxf(0.0, delta))
	var next := ceili(remaining)
	if next != seconds_left:
		seconds_left = next
		timer_changed.emit(seconds_left)
	if remaining <= 0.0:
		status = "TIME UP"
		status_changed.emit(status)

func apply_impact(impact: Dictionary) -> void:
	var duel := get_node_or_null("../DuelSession")
	if duel != null and not duel.combat_allowed():
		return
	var id := int(impact.get("id", 0))
	if id <= last_processed_id:
		return
	last_processed_id = id
	if status != "ACTIVE":
		return
	var damage := 0
	var profile := Catalog.by_id(str(impact.get("profile_id", "")))
	if impact.get("kind") == "TARGET" and profile != null:
		damage = clampi(profile.damage_for(str(impact.get("region", ""))), 0, health)
	if damage > 0:
		health -= damage
		health_changed.emit(health, max_health)
	if health == 0:
		status = "COMPLETE"
		status_changed.emit(status)
	last_event = {"id": id, "kind": impact.get("kind", "INVALID"), "region": impact.get("region", ""), "damage": damage, "health": health}
	result_event.emit(last_event.duplicate())
