class_name Regions
## The list of regions, from the easiest to the hardest.

const FILES: Array[GDScript] = [
	preload("res://world/regions/greenwake.gd"),
	preload("res://world/regions/amberfields.gd"),
	preload("res://world/regions/silverstrand.gd"),
	preload("res://world/regions/mirefen.gd"),
	preload("res://world/regions/thornwild.gd"),
	preload("res://world/regions/redscar.gd"),
	preload("res://world/regions/sunscour.gd"),
	preload("res://world/regions/greyspine.gd"),
	preload("res://world/regions/gloamwood.gd"),
	preload("res://world/regions/frostreach.gd"),
	preload("res://world/regions/cinderfell.gd"),
	preload("res://world/regions/shattered_crown.gd"),
]

static var _all: Array[RegionData] = []


static func all() -> Array[RegionData]:
	if _all.is_empty():
		for i in FILES.size():
			var region: RegionData = FILES[i].new()
			region.tier = i
			_all.append(region)
	return _all


## The region whose gear fits a level.
static func tier_for_level(level: int) -> int:
	for region in all():
		if level <= region.levels.y:
			return region.tier
	return all().size() - 1


static func of_boss(data: EnemyData) -> RegionData:
	for region in all():
		if region.boss == data:
			return region
	return all()[0]


static func find(id: StringName) -> RegionData:
	for region in all():
		if region.id == id:
			return region
	return null
