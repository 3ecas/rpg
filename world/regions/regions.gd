class_name Regions
## Finds the regions in data/regions/, from the easiest to the hardest.

const FOLDER := "res://data/regions"

static var _all: Array[RegionData] = []
static var _areas: Array[AreaPlace] = []


static func all() -> Array[RegionData]:
	if _all.is_empty():
		for folder in Content.folders_in(FOLDER):
			if not ResourceLoader.exists(folder.path_join("region.tres")) or not ResourceLoader.exists(folder.path_join("boss.tres")):
				push_error("%s needs a region.tres and a boss.tres" % folder)
				continue
			var region: RegionData = load(folder.path_join("region.tres"))
			region.boss = load(folder.path_join("boss.tres"))
			region.mobs.assign(Content.load_all(folder.path_join("mobs")))
			region.animals.assign(Content.load_all(folder.path_join("animals")))
			_all.append(region)
		_all.sort_custom(func(a: RegionData, b: RegionData) -> bool: return a.levels.x < b.levels.x)
		for i in _all.size():
			_all[i].tier = i
			if _all[i].areas.is_empty():
				_all[i].areas.append(AreaPlace.new())
			for area in _all[i].areas:
				area.belong_to(_all[i], _areas.size())
				_areas.append(area)
	return _all


## The named parts of all regions, in one list.
static func areas() -> Array[AreaPlace]:
	all()
	return _areas


## The main story goes through these. Islands have stories of their own.
static func mainland() -> Array[RegionData]:
	return all().filter(func(region: RegionData) -> bool: return not region.is_island)


## The region whose gear fits a level.
static func tier_for_level(level: int) -> int:
	for region in mainland():
		if level <= region.levels.y:
			return region.tier
	return all().size() - 1


static func find(id: StringName) -> RegionData:
	for region in all():
		if region.id == id:
			return region
	return null
