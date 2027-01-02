class_name AreaPlace
extends Resource
## A named part of a region, with its own kind of land and its own creatures.

enum Land { PLAIN, WOODS, MEADOW, LAKES, HILLS, BARREN }

@export var title := ""
@export_multiline var description := ""
@export var land := Land.PLAIN
## Where it lies, from the center of the region at (0, 0) to its edges at -1 and 1.
@export var place := Vector2.ZERO
## Id of the creature that is found here most. Empty means all alike.
@export var mob: StringName

## Filled in by regions.gd, like everything below.
## Looked up, because a region and its areas must not keep each other alive.
var region: RegionData:
	get: return Regions.all()[_tier]
## Place in the list of all areas of the world.
var index := 0
var trees := 0.0
var rocks := 0.0
var cliffs := 0.0
var lakes := 0.0
## The creatures that live here, the most common one first. Filled in by camps.gd.
var residents: Array[EnemyData] = []
var _tier := 0


func belong_to(owner: RegionData, number: int) -> void:
	_tier = owner.tier
	index = number
	trees = owner.trees
	rocks = owner.rocks
	cliffs = owner.cliffs
	lakes = 0.0
	match land:
		Land.WOODS:
			trees = minf(trees * 1.5 + 0.15, 1.0)
		Land.MEADOW:
			trees *= 0.35
			cliffs *= 0.2
		Land.LAKES:
			trees *= 0.8
			cliffs *= 0.3
			lakes = 0.5
		Land.HILLS:
			trees *= 0.7
			rocks *= 1.8
			cliffs = minf(cliffs + 0.16, 0.6)
		Land.BARREN:
			trees *= 0.25
			rocks *= 1.5


func tint(grass: Color) -> Color:
	match land:
		Land.WOODS: return grass.darkened(0.13)
		Land.MEADOW: return grass.lightened(0.09)
		Land.LAKES: return grass.lerp(region.water, 0.14)
		Land.HILLS: return grass.lerp(region.rock, 0.25)
		Land.BARREN: return grass.lerp(region.shore, 0.38)
	return grass


func mob_data() -> EnemyData:
	for data in region.mobs:
		if data.id == mob:
			return data
	return null
