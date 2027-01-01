class_name ArmorType
extends ItemType
## One piece of armor. What it gives follows from its weight and its share.

@export_group("Armor")
@export var slot := ItemData.GearSlot.CHEST
@export var weight: ArmorWeight
## The part of a full set this piece counts for. All five together make 1.
@export_range(0.0, 1.0, 0.01) var share := 0.2


func _fill(item: ItemData, region: RegionData) -> void:
	var level := region.gear_level()
	var kind := weight if weight != null else ArmorWeight.new()
	item.kind = ItemData.Kind.ARMOR
	item.gear_slot = slot
	item.armor = maxi(roundi(Scaling.armor_set(level) * share * kind.armor), 1)
	item.health = roundi(Scaling.power(level) * 40.0 * share * kind.health)
	item.might = kind.might * share * 5.0
	item.critical = kind.critical * share * 5.0


func is_loot() -> bool:
	return true
