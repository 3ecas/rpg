class_name ChestLoot
## What is inside chests. The numbered ones are in the starting cave.

## Items are [item, count] pairs.
const CHESTS := {
	"1": [
		[preload("res://items/armor/cap.tres"), 1],
		[preload("res://items/consumables/health_potion.tres"), 2],
	],
	"2": [
		[preload("res://items/weapons/sword.tres"), 1],
		[preload("res://items/armor/shield.tres"), 1],
		[preload("res://items/armor/trousers.tres"), 1],
	],
	"3": [
		[preload("res://items/armor/vest.tres"), 1],
		[preload("res://items/armor/boots.tres"), 1],
		[preload("res://items/consumables/swift_potion.tres"), 1],
	],
}


## For the chests in old ruins.
static func for_tier(tier: int) -> Array:
	return [
		[Loot.gear(tier, maxi(Rarity.roll(2.0), Rarity.UNCOMMON)), 1],
		[Items.tiered(&"gem", tier), randi_range(1, 3)],
		[Items.tiered(&"potion", tier), 2],
	]
