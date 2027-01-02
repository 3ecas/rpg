class_name ChestLoot
## What is inside chests. The numbered ones are in the starting cave.

## Items are [item, count] pairs.
const CHESTS := {
	"1": [
		[preload("res://data/items/starting/cap.tres"), 1],
		[preload("res://data/items/starting/health_potion.tres"), 2],
	],
	"2": [
		[preload("res://data/items/starting/sword.tres"), 1],
		[preload("res://data/items/starting/shield.tres"), 1],
		[preload("res://data/items/starting/trousers.tres"), 1],
	],
	"3": [
		[preload("res://data/items/starting/vest.tres"), 1],
		[preload("res://data/items/starting/boots.tres"), 1],
		[preload("res://data/items/starting/swift_potion.tres"), 1],
	],
}


## Chance of a ruin to hold the legendary of its region.
const RUIN_LEGENDARY := 0.15


## For the chests in old ruins.
static func for_tier(tier: int) -> Array:
	var loot := [
		[Loot.gear(tier, maxi(Rarity.roll(2.0), Rarity.UNCOMMON)), 1],
		[Items.tiered(&"gem", tier), randi_range(1, 3)],
		[Items.tiered(&"potion", tier), 2],
	]
	for legendary in Legendaries.in_ruins(Regions.all()[tier].id):
		if randf() < RUIN_LEGENDARY:
			loot.append([Items.find(legendary.id), 1])
	return loot
