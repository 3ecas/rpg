class_name Camps
extends RefCounted
## Places the spawning areas of the whole world. Every named area has its own
## creatures: the one it is known for, and one or two neighbors. Nothing spawns
## outside of a camp, except at lairs, ruins and outposts.

## There is room for one camp in every square of this many tiles.
const STEP := 14
const RADIUS := Vector2(4.0, 6.5)
## Tiles between a camp and the nearest road, so that roads are safe.
const ROAD_ROOM := 1.0
## Parts of all camps that are animals, and the creature the area is known for.
const ANIMALS := 0.3
const FAVORITE := 0.6
## Every creature has at least this many, so each quest can be done.
const AT_LEAST := 4
## Camps closer together than this, in tiles, share one circle on the map.
const TOGETHER := 52.0

var all: Array[Camp] = []

var _map: WorldMap
var _by_chunk: Dictionary[Vector2i, Array] = {}
var _by_mob: Dictionary[StringName, Array] = {}
## Creature -> circles around its camps: x, y and radius in tiles.
var _circles: Dictionary[StringName, PackedVector3Array] = {}


func _init(map: WorldMap) -> void:
	_map = map
	for region in map.regions:
		_share_out(region)
	@warning_ignore("integer_division")
	var grid := WorldMap.BOUNDS.size / STEP
	# One thread is faster here: many would wait for each other at the map.
	for y in grid.y:
		var middle := WorldMap.BOUNDS.position.y + (y + 0.5) * STEP
		var busy := PackedVector3Array()
		for site in map.sites:
			var reach := site.size() * 1.15 + ChunkPlan.QUIET
			if absf(site.cell.y - middle) < reach + STEP:
				busy.append(Vector3(site.cell.x, site.cell.y, reach))
		for x in grid.x:
			var camp := _try_camp(Vector2i(x, y), busy)
			if camp != null:
				all.append(camp)
	_help_rare()
	for camp in all:
		_by_chunk.get_or_add(Vector2i((camp.center / ChunkPlan.SIZE).floor()), []).append(camp)
		_by_mob.get_or_add(camp.mob.id, []).append(camp)


func in_chunk(chunk: Vector2i) -> Array:
	return _by_chunk.get(chunk, [])


func of(mob: StringName) -> Array:
	return _by_mob.get(mob, [])


## Circles around all places where a creature lives, as x, y and radius in tiles.
func circles_of(mob: StringName) -> PackedVector3Array:
	if not _circles.has(mob):
		_circles[mob] = _surround(of(mob).duplicate())
	return _circles[mob]


func _surround(camps: Array) -> PackedVector3Array:
	var circles := PackedVector3Array()
	# Starts where most of them are.
	var crowds: Dictionary[Camp, int] = {}
	for first: Camp in camps:
		crowds[first] = 0
		for other: Camp in camps:
			if first.center.distance_to(other.center) < TOGETHER:
				crowds[first] += 1
	camps.sort_custom(func(a: Camp, b: Camp) -> bool: return crowds[a] > crowds[b])
	while not camps.is_empty():
		var first: Camp = camps[0]
		var group := camps.filter(func(camp: Camp) -> bool: return camp.center.distance_to(first.center) < TOGETHER)
		camps = camps.filter(func(camp: Camp) -> bool: return camp not in group)
		var middle := Vector2.ZERO
		for camp: Camp in group:
			middle += camp.center / group.size()
		var radius := 0.0
		for camp: Camp in group:
			radius = maxf(radius, middle.distance_to(camp.center) + camp.radius)
		circles.append(Vector3(middle.x, middle.y, radius + 1.0))
	return circles


## Gives every area its creatures. Those that no area is known for get a home first.
func _share_out(region: RegionData) -> void:
	var waiting := region.mobs.filter(func(mob: EnemyData) -> bool:
		return not region.areas.any(func(area: AreaPlace) -> bool: return area.mob == mob.id))
	waiting.append_array(region.mobs)
	for area in region.areas:
		area.residents.clear()
		if area.mob_data() != null:
			area.residents.append(area.mob_data())
	for i in maxi(region.areas.size(), waiting.size() - region.mobs.size()):
		var area := region.areas[i % region.areas.size()]
		for k in waiting.size():
			if waiting[k] not in area.residents:
				area.residents.append(waiting.pop_at(k))
				break


func _try_camp(square: Vector2i, busy: PackedVector3Array) -> Camp:
	var random := RandomNumberGenerator.new()
	random.seed = hash([WorldMap.SHAPE.world_seed, "camp", square])
	var camp := Camp.new()
	camp.radius = random.randf_range(RADIUS.x, RADIUS.y)
	var corner := Vector2(WorldMap.BOUNDS.position + square * STEP)
	camp.center = (corner + Vector2(random.randf_range(3.0, STEP - 3.0), random.randf_range(3.0, STEP - 3.0))).round()
	if _map.is_open_sea(camp.center) or not _is_quiet(camp, busy):
		return null
	var found := _map.terrain(camp.center.x, camp.center.y)
	if not Ground.is_open(found.y):
		return null
	camp.area = _map.areas[found.x]
	var region := camp.area.region
	camp.is_animal = random.randf() < ANIMALS and not region.animals.is_empty()
	if camp.is_animal:
		camp.mob = region.animals[random.randi() % region.animals.size()]
	elif camp.area.residents.is_empty() or random.randf() < FAVORITE:
		camp.mob = camp.area.residents[0] if not camp.area.residents.is_empty() else region.mobs[random.randi() % region.mobs.size()]
	else:
		camp.mob = camp.area.residents[random.randi() % camp.area.residents.size()]
	return camp


## Away from roads, settlements and other places. Those are x, y and a distance.
func _is_quiet(camp: Camp, busy: PackedVector3Array) -> bool:
	if WorldMap.CAVE_RECT.grow(roundi(camp.radius) + 12).has_point(Vector2i(camp.center)):
		return false
	for place in busy:
		if absf(place.x - camp.center.x) < place.z + camp.radius and Vector2(place.x, place.y).distance_to(camp.center) < place.z + camp.radius * 0.5:
			return false
	var reach := Vector2.ONE * (camp.radius + ROAD_ROOM)
	var from := Vector2i(((camp.center - reach) / ChunkPlan.SIZE).floor())
	var to := Vector2i(((camp.center + reach) / ChunkPlan.SIZE).floor())
	for y in range(from.y, to.y + 1):
		for x in range(from.x, to.x + 1):
			for stamp in _map.stamps_in(Vector2i(x, y)):
				if Vector2(stamp.x, stamp.y).distance_to(camp.center) < stamp.z + camp.radius + ROAD_ROOM:
					return false
	return true


## Creatures with too few camps take over some of the most common one.
func _help_rare() -> void:
	var by_region: Dictionary[RegionData, Dictionary] = {}
	for region in _map.regions:
		by_region[region] = {}
		for mob in region.mobs + region.animals:
			by_region[region][mob] = []
	for camp in all:
		by_region[camp.area.region][camp.mob].append(camp)
	for region in by_region:
		_even_out(region, by_region[region])


func _even_out(region: RegionData, counts: Dictionary) -> void:
	for mob: EnemyData in counts:
		while counts[mob].size() < AT_LEAST:
			var most: EnemyData = counts.keys().reduce(func(a: EnemyData, b: EnemyData) -> EnemyData:
				return a if counts[a].size() >= counts[b].size() else b)
			if counts[most].size() <= AT_LEAST:
				break
			@warning_ignore("integer_division")
			var camp: Camp = counts[most].pop_at(counts[most].size() / 2)
			camp.mob = mob
			camp.is_animal = mob in region.animals
			counts[mob].append(camp)
