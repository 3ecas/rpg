class_name Harvests
## What can be gathered in each region, and how each kind looks.

## Tool, drops from and to, seconds, radius from and to.
const KINDS := {
	&"wood": [ItemData.Tool.AXE, 2, 4, 5.0, 8.0, 14.0],
	&"stone": [ItemData.Tool.PICKAXE, 2, 4, 5.0, 6.0, 10.0],
	&"ore": [ItemData.Tool.PICKAXE, 2, 3, 5.0, 6.0, 8.0],
	&"gem": [ItemData.Tool.PICKAXE, 1, 2, 5.0, 5.0, 6.0],
	&"herb": [ItemData.Tool.NONE, 1, 3, 5.0, 3.5, 4.5],
	&"fruit": [ItemData.Tool.NONE, 1, 3, 5.0, 3.5, 4.5],
}

static var _all: Dictionary[StringName, HarvestData] = {}


static func of(region: RegionData, kind: StringName) -> HarvestData:
	return _all[StringName("%s_%d" % [kind, region.tier])]


## Called once before any thread asks for one.
static func build() -> void:
	for region in Regions.all():
		for kind: StringName in KINDS:
			var row: Array = KINDS[kind]
			var data := HarvestData.new()
			data.tool = row[0]
			data.drop = Items.tiered(kind, region.tier)
			data.drop_min = row[1]
			data.drop_max = row[2]
			data.seconds = row[3]
			data.radius_min = row[4]
			data.radius_max = row[5]
			data.color = data.drop.color
			match kind:
				&"wood":
					data.shape = region.tree_shape
					data.color = region.grass_dark.lerp(region.materials.wood[1], 0.25).darkened(0.12)
					data.trunk = region.materials.wood[1]
				&"gem":
					data.shape = EnemyData.Shape.DIAMOND
				&"herb":
					data.shape = EnemyData.Shape.STAR
				&"fruit":
					data.shape = EnemyData.Shape.CIRCLE
				_:
					data.shape = EnemyData.Shape.HEXAGON
			_all[StringName("%s_%d" % [kind, region.tier])] = data
