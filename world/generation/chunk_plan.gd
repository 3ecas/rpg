class_name ChunkPlan
extends RefCounted
## Everything in one square part of the world, worked out on a worker thread.
## chunk.gd turns this into nodes.

const SIZE := 32
const PAD := 2
const WIDTH := SIZE + PAD * 2
## One possible tree or rock per this many tiles.
const SPACING := 3
## Mobs keep this many tiles away from sites.
const QUIET := 9.0

var chunk: Vector2i
## Ground in this chunk and PAD tiles around it, row by row.
var ground := PackedByteArray()
var tiers := PackedByteArray()
## [HarvestData, position, radius]
var resources: Array = []
## [EnemyData, level, position, is elite]
var mobs: Array = []
## [position, size, color] of small things on the ground.
var details: Array = []
## Chests: positions and the tier of what is inside.
var chests: Array = []

var _map: WorldMap
var _cave: PackedByteArray
var _random := RandomNumberGenerator.new()
var _sites: Array[Site] = []


func _init(map: WorldMap, cave: PackedByteArray, at: Vector2i) -> void:
	_map = map
	_cave = cave
	chunk = at
	_random.seed = hash([WorldMap.SEED, at])
	var middle := Vector2(chunk * SIZE) + Vector2(SIZE, SIZE) / 2.0
	for site in map.sites:
		if Vector2(site.cell).distance_to(middle) < site.size() * 1.25 + SIZE:
			_sites.append(site)
	_plan_ground()
	_plan_sites()
	_plan_mobs()
	_plan_resources()
	_plan_details()


func origin() -> Vector2i:
	return chunk * SIZE


func ground_at(cell: Vector2i) -> int:
	var local := cell - origin() + Vector2i(PAD, PAD)
	return ground[local.y * WIDTH + local.x]


func region_at(cell: Vector2i) -> RegionData:
	var local := cell - origin() + Vector2i(PAD, PAD)
	return _map.regions[tiers[local.y * WIDTH + local.x]]


static func center_of(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * FlatTiles.SIZE


func _plan_ground() -> void:
	ground.resize(WIDTH * WIDTH)
	tiers.resize(WIDTH * WIDTH)
	var start := origin() - Vector2i(PAD, PAD)
	var near_cave := WorldMap.CAVE_RECT.grow(20).intersects(Rect2i(start, Vector2i(WIDTH, WIDTH)))
	for y in WIDTH:
		for x in WIDTH:
			var cell := start + Vector2i(x, y)
			var found := _map.terrain(cell.x, cell.y)
			if near_cave and _in_cave_hill(cell):
				found.y = Ground.ROCK
			for site in _sites:
				var depth := site.depth(cell)
				if depth < 1.0:
					found = Vector2i(site.region.tier, Ground.TOWN if depth < 0.72 and site.is_settlement() else Ground.SHORE \
							if depth < 0.55 else Ground.GRASS)
			ground[y * WIDTH + x] = found.y
			tiers[y * WIDTH + x] = found.x
	for stamp in _map.stamps_in(chunk):
		var reach := stamp.z
		for y in range(maxi(floori(stamp.y - reach) - start.y, 0), mini(ceili(stamp.y + reach) - start.y + 1, WIDTH)):
			for x in range(maxi(floori(stamp.x - reach) - start.x, 0), mini(ceili(stamp.x + reach) - start.x + 1, WIDTH)):
				if Vector2(start.x + x - stamp.x, start.y + y - stamp.y).length() <= reach:
					var index := y * WIDTH + x
					if ground[index] != Ground.BRIDGE:
						ground[index] = Ground.BRIDGE if ground[index] == Ground.WATER else Ground.ROAD
	if near_cave:
		_cut_out_cave(start)
	_mark_edges()


## The cave lies inside a hill with a ragged outline.
func _in_cave_hill(cell: Vector2i) -> bool:
	var rect := WorldMap.CAVE_RECT
	var outside := Vector2(cell - cell.clamp(rect.position, rect.end)).length()
	return outside < 7.0 + sin(cell.x * 0.31) * 2.5 + cos(cell.y * 0.37 + cell.x * 0.11) * 3.0


## The cave draws its own floor, so there is no ground below it.
func _cut_out_cave(start: Vector2i) -> void:
	for y in WIDTH:
		for x in WIDTH:
			var cell := start + Vector2i(x, y)
			if WorldMap.CAVE_RECT.has_point(cell):
				ground[y * WIDTH + x] = Ground.NONE if _cave[cell.y * WorldMap.CAVE_RECT.size.x + cell.x] == 1 else Ground.ROCK


func _mark_edges() -> void:
	for y in range(1, WIDTH - 1):
		for x in range(1, WIDTH - 1):
			var at := y * WIDTH + x
			if ground[at] == Ground.ROCK or ground[at] == Ground.WATER:
				if ground[at - 1] < Ground.ROCK or ground[at + 1] < Ground.ROCK \
						or ground[at - WIDTH] < Ground.ROCK or ground[at + WIDTH] < Ground.ROCK:
					ground[at] += Ground.ROCK_EDGE - Ground.ROCK


func _plan_sites() -> void:
	for site in _sites:
		if Vector2i((Vector2(site.cell) / SIZE).floor()) != chunk:
			continue
		var region := site.region
		if site.kind == Site.Kind.LAIR:
			mobs.append([region.boss, region.levels.y, site.position(), false])
		elif site.kind == Site.Kind.RUIN:
			chests.append([site.position(), region.tier])
			for i in 3:
				var at := site.position() + Vector2.from_angle(i * TAU / 3.0 + _random.randf()) * 48.0
				mobs.append([_pick_mob(region), mini(_map.level_at(site.cell, region) + 1, region.levels.y), at, i == 0])


func _plan_mobs() -> void:
	for i in 5:
		_plan_group(false)
	for i in 2:
		_plan_group(true)


func _plan_group(is_animals: bool) -> void:
	var middle := origin() + Vector2i(_random.randi_range(2, SIZE - 3), _random.randi_range(2, SIZE - 3))
	if not _is_quiet(middle):
		return
	var region := region_at(middle)
	var data: EnemyData = region.animals[_random.randi() % region.animals.size()] if is_animals else _pick_mob(region)
	var level := _map.level_at(middle, region)
	for i in _random.randi_range(data.group.x, data.group.y):
		var cell := middle + Vector2i(_random.randi_range(-3, 3), _random.randi_range(-3, 3))
		if _is_inside(cell) and Ground.is_open(ground_at(cell)):
			mobs.append([data, clampi(level + _random.randi_range(-1, 0), region.levels.x, region.levels.y), center_of(cell),
					not is_animals and _random.randf() < 0.04])


## The first mobs on a region's list are the weaker ones and live near its towns.
func _pick_mob(region: RegionData) -> EnemyData:
	return region.mobs[_random.randi() % region.mobs.size()]


func _is_inside(cell: Vector2i) -> bool:
	return Rect2i(origin(), Vector2i(SIZE, SIZE)).has_point(cell)


## Open ground, away from roads and sites.
func _is_quiet(cell: Vector2i) -> bool:
	if not Ground.is_open(ground_at(cell)):
		return false
	for site in _sites:
		if Vector2(site.cell).distance_to(cell) < site.size() * 1.1 + QUIET:
			return false
	for stamp in _map.stamps_in(chunk):
		if Vector2(stamp.x, stamp.y).distance_squared_to(cell) < 25.0:
			return false
	return true


func _plan_resources() -> void:
	for y in range(0, SIZE, SPACING):
		for x in range(0, SIZE, SPACING):
			var cell := origin() + Vector2i(x, y) + Vector2i(_random.randi_range(0, 2), _random.randi_range(0, 2))
			if not _is_inside(cell) or not Ground.is_open(ground_at(cell)):
				continue
			var region := region_at(cell)
			var data := _pick_resource(region, _map.forest(cell.x, cell.y))
			if data == null:
				continue
			var radius := _random.randf_range(data.radius_min, data.radius_max)
			var at := center_of(cell) + Vector2(_random.randf_range(-6, 6), _random.randf_range(-6, 6))
			if _has_room(cell, at, radius):
				resources.append([data, at, radius])


func _pick_resource(region: RegionData, woods: float) -> HarvestData:
	if _random.randf() < region.trees * woods:
		return Harvests.of(region, &"wood")
	var roll := _random.randf() / region.rocks
	if roll < 0.55:
		return Harvests.of(region, &"stone")
	if roll < 0.9:
		return Harvests.of(region, &"ore")
	if roll < 0.95:
		return Harvests.of(region, &"gem")
	roll = _random.randf()
	if roll < 0.02:
		return Harvests.of(region, &"herb")
	return Harvests.of(region, &"fruit") if roll < 0.04 else null


func _has_room(cell: Vector2i, at: Vector2, radius: float) -> bool:
	for offset: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if not Ground.is_open(ground_at(cell + offset)):
			return false
	for site in _sites:
		if site.contains(cell):
			return false
	for mob in mobs:
		if at.distance_to(mob[2]) < radius + mob[0].radius + 4.0:
			return false
	return true


func _plan_details() -> void:
	for i in 70:
		var cell := origin() + Vector2i(_random.randi_range(0, SIZE - 1), _random.randi_range(0, SIZE - 1))
		if not Ground.is_open(ground_at(cell)):
			continue
		var region := region_at(cell)
		var at := center_of(cell) + Vector2(_random.randf_range(-6, 6), _random.randf_range(-6, 6))
		if _random.randf() < 0.25:
			details.append([at, 2.0, region.materials.herb[1]])
		else:
			details.append([at, _random.randf_range(2.0, 4.0), region.grass_dark.darkened(0.18)])
