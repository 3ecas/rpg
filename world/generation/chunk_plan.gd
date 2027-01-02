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
var areas := PackedByteArray()
## [HarvestData, position, radius]
var resources: Array = []
## [EnemyData, level, position, is elite, region]
var mobs: Array = []
## Soldiers on the roads: [position, level, region, both sides at once]
var squads: Array = []
## Small things on the ground: kind -> numbers, see small_things.gd.
var details: Dictionary[StringName, PackedFloat32Array] = {}
## The region in the middle, which decides what they are.
var main_region: RegionData
## The arrays of the mesh of the ground.
var surface: Array = []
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
	_random.seed = hash([WorldMap.SHAPE.world_seed, at])
	var middle := Vector2(chunk * SIZE) + Vector2(SIZE, SIZE) / 2.0
	for site in map.sites:
		if Vector2(site.cell).distance_to(middle) < site.size() * 1.25 + SIZE:
			_sites.append(site)
	_plan_ground()
	_plan_sites()
	_plan_mobs()
	_plan_squads()
	_plan_resources()
	_plan_details()
	surface = GroundShape.build(self)


func origin() -> Vector2i:
	return chunk * SIZE


func ground_at(cell: Vector2i) -> int:
	var local := cell - origin() + Vector2i(PAD, PAD)
	return ground[local.y * WIDTH + local.x]


func area_at(cell: Vector2i) -> AreaPlace:
	var local := cell - origin() + Vector2i(PAD, PAD)
	return _map.areas[areas[local.y * WIDTH + local.x]]


static func center_of(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * FlatTiles.SIZE


func _plan_ground() -> void:
	ground.resize(WIDTH * WIDTH)
	areas.resize(WIDTH * WIDTH)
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
					var area := found.x if _map.areas[found.x].region == site.region else site.region.areas[0].index
					found = Vector2i(area, Ground.TOWN if depth < 0.72 and site.is_settlement() else Ground.SHORE \
							if depth < 0.55 else Ground.GRASS)
			ground[y * WIDTH + x] = found.y
			areas[y * WIDTH + x] = found.x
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
			mobs.append([region.boss, region.levels.y, site.position(), false, region])
		elif site.kind == Site.Kind.RUIN:
			chests.append([site.position(), region.tier])
			for i in 3:
				var at := site.position() + Vector2.from_angle(i * TAU / 3.0 + _random.randf()) * 48.0
				mobs.append([_pick_mob(area_at(site.cell)), mini(_map.level_at(site.cell, region) + 1, region.levels.y), at, i == 0, region])


func _plan_mobs() -> void:
	for i in 5:
		_plan_group(false)
	for i in 2:
		_plan_group(true)


func _plan_group(is_animals: bool) -> void:
	var middle := origin() + Vector2i(_random.randi_range(2, SIZE - 3), _random.randi_range(2, SIZE - 3))
	if not _is_quiet(middle):
		return
	var area := area_at(middle)
	var region := area.region
	var data: EnemyData = region.animals[_random.randi() % region.animals.size()] if is_animals else _pick_mob(area)
	var level := _map.level_at(middle, region)
	for i in _random.randi_range(data.group.x, data.group.y):
		var cell := middle + Vector2i(_random.randi_range(-3, 3), _random.randi_range(-3, 3))
		if _is_inside(cell) and Ground.is_open(ground_at(cell)):
			mobs.append([data, clampi(level + _random.randi_range(-1, 0), region.levels.x, region.levels.y), center_of(cell),
					not is_animals and _random.randf() < Scaling.BALANCE.elite_chance, region])


## Patrols walk the roads, and where no side rules they run into each other.
## The first region is too far from the war.
func _plan_squads() -> void:
	var stamps := _map.stamps_in(chunk)
	if stamps.is_empty() or _random.randf() > Scaling.BALANCE.patrol_chance:
		return
	var stamp := stamps[_random.randi() % stamps.size()]
	var cell := Vector2i(Vector2(stamp.x, stamp.y).round())
	if not _is_inside(cell):
		return
	var region := area_at(cell).region
	for site in _sites:
		if Vector2(site.cell).distance_to(cell) < site.size() * 1.25 + QUIET:
			return
	if region.tier > 0:
		squads.append([center_of(cell), _map.level_at(cell, region), region, region.faction == &"" and _random.randf() < 0.6])


## Half of them are the creature this area is known for.
func _pick_mob(area: AreaPlace) -> EnemyData:
	var favorite := area.mob_data()
	if favorite != null and _random.randf() < 0.5:
		return favorite
	var region := area.region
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
			var data := _pick_resource(area_at(cell), _map.forest(cell.x, cell.y))
			if data == null:
				continue
			var radius := _random.randf_range(data.radius_min, data.radius_max)
			var at := center_of(cell) + Vector2(_random.randf_range(-6, 6), _random.randf_range(-6, 6))
			if _has_room(cell, at, radius):
				resources.append([data, at, radius])


func _pick_resource(area: AreaPlace, woods: float) -> HarvestData:
	var region := area.region
	if _random.randf() < area.trees * woods:
		return Harvests.pick(region, HarvestType.Where.FOREST, 0.0)
	var found := Harvests.pick(region, HarvestType.Where.ROCKS, _random.randf() / maxf(area.rocks, 0.01))
	return found if found != null else Harvests.pick(region, HarvestType.Where.OPEN, _random.randf())


func _has_room(cell: Vector2i, at: Vector2, radius: float) -> bool:
	for offset: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if not Ground.is_open(ground_at(cell + offset)):
			return false
	for site in _sites:
		if site.contains(cell):
			return false
	for stamp in _map.stamps_in(chunk):
		if center_of(Vector2i.ZERO).distance_to(at - Vector2(stamp.x, stamp.y) * FlatTiles.SIZE) < stamp.z * FlatTiles.SIZE + radius:
			return false
	for mob in mobs:
		if at.distance_to(mob[2]) < radius + mob[0].radius + 4.0:
			return false
	return true


func _plan_details() -> void:
	@warning_ignore("integer_division")
	main_region = area_at(origin() + Vector2i(SIZE, SIZE) / 2).region
	if WorldMap.CAVE_RECT.intersects(Rect2i(origin(), Vector2i(SIZE, SIZE))) and ground.has(Ground.NONE):
		_plant(&"pebbles", 14)
		_plant(&"bones", 3)
		return
	for kind in main_region.small_things:
		_plant(kind, main_region.small_things[kind])


## Most of them grow in groups, so the land has full and bare places.
func _plant(kind: StringName, count: int) -> void:
	var numbers := PackedFloat32Array()
	var group := 9 if kind == &"tuft" else 5 if count > 12 else 2
	var middle := Vector2.ZERO
	for i in count:
		if i % group == 0:
			middle = Vector2(_random.randf(), _random.randf()) * SIZE
		var at := middle + Vector2.from_angle(_random.randf() * TAU) * sqrt(_random.randf()) * (1.0 + group * 0.28)
		var cell := Vector2i(at.floor())
		if cell.x < 0 or cell.y < 0 or cell.x >= SIZE or cell.y >= SIZE or not _can_grow(kind, cell + origin()):
			continue
		var color := Color.WHITE
		if kind in SmallThings.GRASSY:
			var area := area_at(cell + origin())
			color = area.tint(area.region.grass).lerp(area.tint(area.region.grass_dark), _random.randf()) * (1.55 if kind == &"tuft" else 1.2)
		numbers.append_array(SmallThings.row(at, GroundShape.WATER_LEVEL + 0.02 if kind in SmallThings.FLOATING else 0.0, _random.randf_range(1.5, 2.4) if kind == &"tuft" else _random.randf_range(1.0, 1.7), color, _random))
	if not numbers.is_empty():
		details[kind] = numbers


func _can_grow(kind: StringName, cell: Vector2i) -> bool:
	var here := ground_at(cell)
	if kind in SmallThings.FLOATING:
		return here == Ground.WATER
	var by_water := false
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var near := ground_at(cell + side)
		if near == Ground.ROCK or near == Ground.ROCK_EDGE:
			return false
		by_water = by_water or near == Ground.WATER_EDGE or near == Ground.WATER
	if kind in SmallThings.BY_WATER:
		return by_water and (Ground.is_open(here) or here == Ground.SHORE)
	if kind in [&"pebbles", &"bones"] and here in [Ground.SHORE, Ground.ROAD, Ground.NONE]:
		return true
	return Ground.is_open(here) and not by_water
