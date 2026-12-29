extends "res://scripts/FocusProfile.gd"
## Fictional game balancing values only; no real-world weapon ballistics.
@export_range(0, 100) var head_damage := 100
@export_range(0, 100) var torso_damage := 55
@export_range(0, 100) var limb_damage := 30
@export_range(50, 2000) var cooldown_ms := 350
@export_range(.05, 1.0) var recovery_seconds := .22
@export_range(.05, .8) var equip_seconds := .22
@export_range(.0, .08) var recoil_distance := .035
@export_enum("Long", "Compact", "Heavy") var silhouette := 0

func damage_for(region: String) -> int:
	match region:
		"HEAD": return head_damage
		"TORSO": return torso_damage
		"LIMB": return limb_damage
	return 0
