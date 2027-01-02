class_name Creatures
## Finds every kind of creature in the world by its id.

const CAVE := "res://data/enemies/cave"

static var _all: Dictionary[StringName, EnemyData] = {}


static func all() -> Dictionary[StringName, EnemyData]:
	if _all.is_empty():
		for data: EnemyData in Content.load_all(CAVE):
			_all[data.id] = data
		for region in Regions.all():
			for data: EnemyData in region.mobs + region.animals + [region.boss]:
				_all[data.id] = data
		for faction in Factions.all():
			for data: EnemyData in faction.soldiers + [faction.commander]:
				_all[data.id] = data
	return _all


static func find(id: StringName) -> EnemyData:
	return all().get(id)


## Where it lives. Null for soldiers and the creatures of the cave.
static func home_of(id: StringName) -> RegionData:
	for region in Regions.all():
		if region.boss.id == id or (region.mobs + region.animals).any(func(data: EnemyData) -> bool: return data.id == id):
			return region
	return null
