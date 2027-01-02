class_name ItemPower
## How strong an item is, as one number from 1 to 100. It is measured by what its
## numbers really are: its level, moved up by what its rarity adds. So a higher
## power is always the stronger item. 100 is a legendary of the last region.

const LOWEST := 1
const HIGHEST := 100

static var _top := 0.0


static func of(item: ItemData) -> int:
	if _top == 0.0:
		for region in Regions.all():
			_top = maxf(_top, _worth(region.gear_level(), Rarity.LEGENDARY))
	return clampi(roundi(remap(_worth(item.level, item.rarity), 1.0, _top, LOWEST, HIGHEST)), LOWEST, HIGHEST)


## The average of everything that is worn. Empty slots count as nothing.
static func of_gear(gear: Dictionary) -> int:
	var total := 0
	for item: ItemData in gear.values():
		total += of(item)
	return roundi(total / float(ItemData.GearSlot.size() - 1))


## The level of a common item that is just as strong.
static func _worth(level: int, rarity: int) -> float:
	return Scaling.level_of(Scaling.power(level) * Rarity.of(rarity).strength)
