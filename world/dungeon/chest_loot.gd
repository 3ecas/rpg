class_name ChestLoot
## What is inside each numbered chest on the map.

## Items are [item, count] pairs.
const CHESTS := {
	"1": {"items": [
		[preload("res://items/armor/cap.tres"), 1],
		[preload("res://items/consumables/health_potion.tres"), 2],
	]},
	"2": {"items": [
		[preload("res://items/weapons/sword.tres"), 1],
		[preload("res://items/armor/shield.tres"), 1],
		[preload("res://items/armor/trousers.tres"), 1],
	], "ability": preload("res://abilities/firebolt/firebolt.tres")},
	"3": {"items": [
		[preload("res://items/armor/vest.tres"), 1],
		[preload("res://items/armor/boots.tres"), 1],
		[preload("res://items/consumables/swift_potion.tres"), 1],
	]},
}
