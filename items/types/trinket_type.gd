class_name TrinketType
extends ItemType
## Talismans, rings and things for the off hand, such as shields.

@export_group("Trinket")
@export var slot := ItemData.GearSlot.TALISMAN
## Compared to a full set of plate.
@export var armor := 0.0
## At level 1.
@export var health := 0.0
## Percent.
@export var might := 0.0
@export var critical := 0.0
@export var move_speed := 0.0
## Might, critical and speed get this much better per region. They already
## multiply the rest, so they grow slowly.
@export var growth := 0.08


func _fill(item: ItemData, region: RegionData) -> void:
	var times := 1.0 + region.tier * growth
	item.kind = ItemData.Kind.ARMOR
	item.gear_slot = slot
	item.armor = roundi(armor * Scaling.armor_set(region.gear_level()))
	item.health = roundi(health * Scaling.power(region.gear_level()))
	item.might = might * times
	item.critical = critical * times
	item.move_speed = move_speed * times


func is_loot() -> bool:
	return true
