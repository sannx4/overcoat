extends Node3D
## Original hero skin is independent of hit volumes.
const HERO = preload("res://assets/characters/anonymous_hero.glb")
const HERO_ORIGIN_Y := 1.16
const REGIONS := [
	["HEAD", "Head", Vector3(0, .53, 0), Vector3(.34, .36, .18), 3],
	["TORSO", "Torso", Vector3(0, 0, 0), Vector3(.52, .72, .18), 2],
	["LIMB", "LeftArm", Vector3(-.38, -.04, 0), Vector3(.26, .70, .18), 1],
	["LIMB", "RightArm", Vector3(.38, -.04, 0), Vector3(.26, .70, .18), 1],
	["LIMB", "LeftLeg", Vector3(-.135, -.73, 0), Vector3(.25, .82, .18), 1],
	["LIMB", "RightLeg", Vector3(.135, -.73, 0), Vector3(.25, .82, .18), 1],
]
func _ready() -> void:
	for definition in REGIONS:
		var region := Area3D.new()
		region.name = definition[1]
		region.position = definition[2]
		region.collision_layer = 4
		region.collision_mask = 0
		region.monitoring = false
		region.monitorable = false
		region.add_to_group("practice_target")
		region.set_meta("hit_region", definition[0])
		region.set_meta("hit_priority", definition[4])
		var collision := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = definition[3]
		collision.shape = box
		region.add_child(collision)
		add_child(region)
	# The imported original mesh is art only; never derive a collider from it.
	var visual := HERO.instantiate() as Node3D
	visual.name = "HeroVisual"
	visual.position.y = -HERO_ORIGIN_Y
	add_child(visual)
