class_name Harvests
## Makes what can be gathered in each region from the files in data/harvest/.

const LEAF := Color(0.36, 0.6, 0.24)

static var _types: Array[HarvestType] = []
## HarvestType -> the version of each region, by tier.
static var _all: Dictionary[HarvestType, Array] = {}


static func types() -> Array[HarvestType]:
	return _types


static func of(region: RegionData, type: HarvestType) -> HarvestData:
	return _all[type][region.tier]


## Picks one for a spot. `roll` is from 0 to 1, and null means the spot stays empty.
static func pick(region: RegionData, where: HarvestType.Where, roll: float) -> HarvestData:
	var limit := 0.0
	for type in _types:
		if type.where == where:
			limit += type.share
			if roll < limit:
				return of(region, type)
	return null


## Called once before any thread asks for one.
static func build() -> void:
	_types.clear()
	for type: HarvestType in Content.load_all("res://data/harvest"):
		if Items.find_type(type.item) == null:
			push_warning("data: %s: there is no item type \"%s\"" % [type.resource_path, type.item])
			continue
		_types.append(type)
		_all[type] = []
		for region in Regions.all():
			_all[type].append(_create(type, region))


static func _create(type: HarvestType, region: RegionData) -> HarvestData:
	var data := HarvestData.new()
	data.tool = type.tool
	data.drop = Items.tiered(type.item, region.tier)
	data.drop_min = type.drop_min
	data.drop_max = type.drop_max
	data.seconds = type.seconds
	data.return_seconds = type.return_seconds
	data.radius_min = type.radius_min
	data.radius_max = type.radius_max
	data.look = type.look
	data.color = data.drop.color
	if type.is_tree:
		data.look = region.tree
		data.color = region.grass_dark.lerp(LEAF, region.leaf_green).lerp(data.drop.color, 0.08)
		data.trunk = data.drop.color
	return data
