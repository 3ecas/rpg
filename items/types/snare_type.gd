class_name SnareType
extends ItemType
## Catches a weakened creature, which then walks with the player.

@export_group("Snare")
## Chance to catch a creature that is almost beaten.
@export_range(0.0, 1.0, 0.01) var power := 0.6


func _fill(item: ItemData, region: RegionData) -> void:
	item.kind = ItemData.Kind.CONSUMABLE
	item.max_stack = 20
	item.cooldown = 1.0
	item.level = region.levels.x
	item.catch_power = power
	item.catch_level = region.levels.y + 2
