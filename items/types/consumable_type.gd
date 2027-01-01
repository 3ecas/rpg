class_name ConsumableType
extends ItemType
## Food and potions.

@export_group("Consumable")
## The part of full health it gives back, for a player of the region's level.
@export_range(0.0, 1.0, 0.01) var heal := 0.0
## The part of their health that companions get back. Wakes up defeated ones.
@export_range(0.0, 1.0, 0.01) var companion_heal := 0.0
@export var haste_seconds := 0.0
## Extra damage in percent.
@export var might := 0.0
## Blows taken are weakened by this many percent.
@export var guard := 0.0
## How long might and guard last.
@export var seconds := 0.0


func _fill(item: ItemData, region: RegionData) -> void:
	item.kind = ItemData.Kind.CONSUMABLE
	item.max_stack = 20
	item.cooldown = 1.0
	item.level = region.levels.x
	item.heal = roundi(Scaling.player_health(region.gear_level()) * heal)
	item.companion_heal = companion_heal
	item.haste_seconds = haste_seconds
	item.buff_might = might
	item.buff_guard = guard
	item.buff_seconds = seconds
