class_name WorldMap
extends RefCounted
## The plan of the whole world. Everything is a function of a tile position, so
## any part can be worked out at any time, in any order and on any thread.
## After _init nothing in here changes.

const SHAPE: WorldShape = preload("res://data/world.tres")
const BOUNDS := Rect2i(-640, -1480, 3136, 2880)
const CAVE_RECT := Rect2i(0, 0, 52, 26)
const CAVE_MOUTH := Vector2i(59, 19)
## Roads are searched on a coarse grid of this many tiles.
const ROAD_STEP := 16
## Roads are never narrower than this to each side, in tiles, so neither rock
## nor water pinches them.
const ROAD_CLEAR := 1.6
## Places without a settlement in each region.
const RUINS_PER_REGION := 4
const OUTPOST_NAMES: Array[String] = ["Keep", "Watch", "Hold", "Gate"]

var regions: Array[RegionData]
var areas: Array[AreaPlace]
var sites: Array[Site] = []
## For drawing the map.
var roads: Array[PackedVector2Array] = []
## Half the width of each, in tiles.
var road_widths := PackedFloat32Array()
## Regions that a road connects.
var neighbors: Dictionary[RegionData, Array] = {}
## The middle of each area as it turned out, in tiles, for names on the map.
var middles := PackedVector2Array()
## The spot closest to that middle which is really part of the area. The middle
## of a bent area can lie outside of it.
var hearts := PackedVector2Array()

## How far each area reaches from there, in tiles.
var reaches := PackedFloat32Array()
## Where creatures live.
var camps: Camps

var _random := RandomNumberGenerator.new()
var _centers := PackedVector2Array()
var _scales := PackedVector2Array()
## 0 for the continent, and a number of its own for every island.
var _lands := PackedInt32Array()
var _area_places := PackedVector2Array()
var _bend_x := _noise(1, 0.0021, 2)
var _bend_y := _noise(2, 0.0021, 2)
var _warp_x := _noise(8, 0.0075, 2)
var _warp_y := _noise(9, 0.0075, 2)
var _edge := _noise(10, 0.022, 1)
var _coast := _noise(3, 0.0062, 2)
var _islets := _noise(11, 0.017, 1)
var _lakes := _noise(12, 0.016, 1)
## How far above the sea the land is, on a grid of ROAD_STEP. Above 0 is land.
var _heights := PackedFloat32Array()
## 1 near islands that are too small for rivers, ponds and cliffs.
var _plain := PackedByteArray()
@warning_ignore("integer_division")
var _grid := BOUNDS.size / ROAD_STEP + Vector2i.ONE
## Ground on the coarse grid: area and kind, row by row.
var _samples: Array = []
var _river := _noise(4, 0.0035, 2)
var _ridge := _noise(5, 0.02, 1)
var _patch := _noise(6, 0.03, 2)
var _forest := _noise(7, 0.014, 2)
## Road stamps by chunk: x and y in tiles, z is half the width.
var _stamps: Dictionary[Vector2i, PackedVector3Array] = {}


func _init() -> void:
	_random.seed = SHAPE.world_seed
	regions = Regions.all()
	areas = Regions.areas()
	for region in regions:
		_centers.append(Vector2(region.center))
		_scales.append(Vector2.ONE / region.size)
		_lands.append(region.tier + 1 if region.is_island else 0)
		neighbors[region] = []
	for area in areas:
		_area_places.append(area.place)
	_shape_land()
	_deepen_sea()
	_take_samples()
	_place_settlements()
	_place_lairs_and_ruins()
	_place_outposts()
	_build_roads()
	camps = Camps.new(self)


static func _noise(number: int, frequency: float, octaves: int) -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = SHAPE.world_seed * 100 + number
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = frequency
	noise.fractal_octaves = octaves
	return noise


## Where a tile lies before coasts and borders were bent.
func _bend(x: float, y: float) -> Vector2:
	var edge := _edge.get_noise_2d(x, y) * SHAPE.ragged
	return Vector2(x + _bend_x.get_noise_2d(x, y) * SHAPE.big_bends + _warp_x.get_noise_2d(x, y) * SHAPE.small_bends + edge,
			y + _bend_y.get_noise_2d(x, y) * SHAPE.big_bends + _warp_y.get_noise_2d(x, y) * SHAPE.small_bends - edge)


## The tile that ends up at a place of the plain plan. The opposite of _bend.
func _unbend(wanted: Vector2) -> Vector2:
	var at := wanted
	for i in 8:
		at += (wanted - _bend(at.x, at.y)) * 0.7
	return at


## How far above the sea a place lies, before small islands are taken away.
func _height(x: float, y: float) -> float:
	var point := _bend(x, y)
	var tier := 0
	var nearest := INF
	# The closest region across the water, to keep a sea around islands.
	var across := INF
	for i in _centers.size():
		var distance := ((point - _centers[i]) * _scales[i]).length_squared()
		if distance < nearest:
			if _lands[i] != _lands[tier]:
				across = nearest
			nearest = distance
			tier = i
		elif distance < across and _lands[i] != _lands[tier]:
			across = distance
	var away := sqrt(nearest)
	var coast := _coast.get_noise_2d(x, y)
	var land := 1.05 + coast * SHAPE.coast - away
	if across < 9.0:
		land = minf(land, (sqrt(across) - away - SHAPE.island_gap + coast * 0.3) * 0.7)
	for bay in SHAPE.bays:
		var from := Vector2(point.x - bay.x, point.y - bay.y).length_squared()
		if from < bay.z * bay.z * 2.0:
			land = minf(land, sqrt(from) / bay.z - 1.0 + coast * 0.5)
	# Nothing may flood the way out of the starting cave.
	if x < 190.0 and x > -60.0 and absf(y) < 110.0:
		land = maxf(land, 0.5 - Vector2(x - CAVE_MOUTH.x, y - CAVE_MOUTH.y).length() / 150.0)
	if land < -0.1 and land > -0.6:
		var islet := _islets.get_noise_2d(x, y) - SHAPE.islets
		if islet > -0.06:
			land = islet * 0.8
	return land


## Works out the height of the whole world, then sinks the dots in the sea.
func _shape_land() -> void:
	var rows: Array = []
	rows.resize(_grid.y)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(y: int) -> void:
		var row := PackedFloat32Array()
		for x in _grid.x:
			row.append(_height(BOUNDS.position.x + x * ROAD_STEP, BOUNDS.position.y + y * ROAD_STEP))
		rows[y] = row, _grid.y, -1, true))
	for row: PackedFloat32Array in rows:
		_heights.append_array(row)
	_plain.resize(_heights.size())
	var seen := PackedByteArray()
	seen.resize(_heights.size())
	for start in _heights.size():
		if seen[start] == 1:
			continue
		var is_land := _heights[start] > 0.0
		var piece := _connected(start, seen)
		if piece.size() < SHAPE.smallest_island:
			for at in piece:
				_heights[at] = -0.4 if is_land else 0.06
		elif is_land and piece.size() <= SHAPE.plain_island:
			for at in piece:
				for next: int in [at - _grid.x - 1, at - _grid.x, at - _grid.x + 1, at - 1, at, at + 1, at + _grid.x - 1, at + _grid.x, at + _grid.x + 1]:
					if next >= 0 and next < _plain.size():
						_plain[next] = 1


## Shallow water only lies along the land, not as patches in the open sea.
func _deepen_sea() -> void:
	var land := PackedByteArray()
	for height in _heights:
		land.append(int(height > 0.0))
	for y in range(1, _grid.y - 1):
		for x in range(1, _grid.x - 1):
			var at := y * _grid.x + x
			var near_land := 0
			for row: int in [-_grid.x, 0, _grid.x]:
				near_land += land[at + row - 1] + land[at + row] + land[at + row + 1]
			if near_land == 0:
				_heights[at] = minf(_heights[at], -0.4)


## All places that hang together with this one, either all land or all water.
func _connected(start: int, seen: PackedByteArray) -> PackedInt32Array:
	var piece := PackedInt32Array([start])
	var is_land := _heights[start] > 0.0
	seen[start] = 1
	var i := 0
	while i < piece.size():
		var at := piece[i]
		var column := at % _grid.x
		i += 1
		for next: int in [at - 1 if column > 0 else -1, at + 1 if column < _grid.x - 1 else -1, at - _grid.x, at + _grid.x]:
			if next >= 0 and next < seen.size() and seen[next] == 0 and (_heights[next] > 0.0) == is_land:
				seen[next] = 1
				piece.append(next)
	return piece


## Natural ground, before sites and roads. x is the number of the area, y the Ground.
func terrain(x: float, y: float) -> Vector2i:
	var wave := _edge.get_noise_2d(x, y) * SHAPE.ragged
	var on_grid := (Vector2(x + wave, y - wave) - Vector2(BOUNDS.position)) / ROAD_STEP
	var corner := Vector2i(on_grid.floor())
	if corner.x < 0 or corner.y < 0 or corner.x >= _grid.x - 1 or corner.y >= _grid.y - 1:
		return Vector2i(0, Ground.WATER)
	var inside := on_grid - Vector2(corner)
	var at := corner.y * _grid.x + corner.x
	var land := lerpf(lerpf(_heights[at], _heights[at + 1], inside.x),
			lerpf(_heights[at + _grid.x], _heights[at + _grid.x + 1], inside.x), inside.y)
	if land < -0.13:
		# The open sea looks the same everywhere.
		return Vector2i(0, Ground.WATER)
	var point := _bend(x, y)
	var tier := 0
	var nearest := INF
	for i in _centers.size():
		var distance := ((point - _centers[i]) * _scales[i]).length_squared()
		if distance < nearest:
			nearest = distance
			tier = i
	var region := regions[tier]
	var number := region.areas[0].index
	var place := (point - _centers[tier]) * _scales[tier]
	var closest := INF
	for i in range(number, number + region.areas.size()):
		var distance := place.distance_squared_to(_area_places[i])
		if distance < closest:
			closest = distance
			number = i
	if land < 0.0:
		return Vector2i(number, Ground.WATER)
	if land < 0.03:
		return Vector2i(number, Ground.SHORE)
	var area := areas[number]
	if _plain[at] == 1:
		return Vector2i(number, Ground.GRASS)
	# A river follows the line where this noise changes sign. It ends at the
	# beach, so it does not cut the coast into crumbs.
	var river := absf(_river.get_noise_2d(x, y)) - region.rivers * 0.014 + maxf(0.1 - land, 0.0) * 0.4
	# Lakes keep away from the coast, so they do not cut it into crumbs.
	var lake := -1.0
	if area.lakes > 0.0:
		lake = _lakes.get_noise_2d(x, y) - 0.62 + area.lakes * 0.6 - maxf(0.3 - land, 0.0) * 4.0
	if river < 0.0 or lake > 0.05:
		return Vector2i(number, Ground.WATER)
	if river < 0.005 or lake > 0.0:
		return Vector2i(number, Ground.SHORE)
	if _ridge.get_noise_2d(x, y) > 0.68 - area.cliffs * 0.85:
		return Vector2i(number, Ground.ROCK)
	return Vector2i(number, Ground.GRASS_DARK if _patch.get_noise_2d(x, y) > 0.1 else Ground.GRASS)


## Looks at the whole world once on a coarse grid, on all processor cores.
func _take_samples() -> void:
	@warning_ignore("integer_division")
	var grid := BOUNDS.size / ROAD_STEP
	_samples.resize(grid.y)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(y: int) -> void:
		var row := PackedVector2Array()
		for x in grid.x:
			row.append(terrain(BOUNDS.position.x + x * ROAD_STEP, BOUNDS.position.y + y * ROAD_STEP))
		_samples[y] = row, grid.y, -1, true))
	var counts := PackedInt32Array()
	counts.resize(areas.size())
	middles.resize(areas.size())
	for y in grid.y:
		for x in grid.x:
			var found: Vector2 = _samples[y][x]
			if found.y != Ground.WATER:
				middles[int(found.x)] += Vector2(BOUNDS.position + Vector2i(x, y) * ROAD_STEP)
				counts[int(found.x)] += 1
	for i in areas.size():
		# As if the area was round, and a bit less, because it is not.
		reaches.append(maxf(sqrt(counts[i] / PI) * ROAD_STEP * 0.85, 16.0))
		middles[i] = middles[i] / counts[i] if counts[i] > 0 else _unbend(Vector2(regions[areas[i].region.tier].center))
	hearts = middles.duplicate()
	var closest := PackedFloat32Array()
	closest.resize(areas.size())
	closest.fill(INF)
	for y in grid.y:
		for x in grid.x:
			var found: Vector2 = _samples[y][x]
			if Ground.is_open(int(found.y)):
				var at := Vector2(BOUNDS.position + Vector2i(x, y) * ROAD_STEP)
				var away := at.distance_squared_to(middles[int(found.x)])
				if away < closest[int(found.x)]:
					closest[int(found.x)] = away
					hearts[int(found.x)] = at

## Quick to ask, and true far from any coast.
func is_open_sea(tile: Vector2) -> bool:
	var corner := Vector2i(((tile - Vector2(BOUNDS.position)) / ROAD_STEP).floor()).clamp(Vector2i.ZERO, _grid - Vector2i(2, 2))
	var at := corner.y * _grid.x + corner.x
	return maxf(maxf(_heights[at], _heights[at + 1]), maxf(_heights[at + _grid.x], _heights[at + _grid.x + 1])) < -0.3


## True close to a river, so that the map can draw thin ones without gaps.
func is_by_river(x: float, y: float, region: RegionData) -> bool:
	return absf(_river.get_noise_2d(x, y)) < region.rivers * 0.014 + 0.007


## How thick the woods are here, from 0 to 1.
func forest(x: float, y: float) -> float:
	return clampf(0.5 + _forest.get_noise_2d(x, y) * 1.6, 0.0, 1.0)


func region_at(cell: Vector2i) -> RegionData:
	return area_at(cell).region


func area_at(cell: Vector2i) -> AreaPlace:
	return areas[terrain(cell.x, cell.y).x]


## The middle of a region as it turned out, in tiles.
func middle_of(region: RegionData) -> Vector2:
	return _unbend(Vector2(region.center))


## Mobs get stronger further from the region's first settlement.
func level_at(cell: Vector2i, region: RegionData) -> int:
	var home := settlement_of(region)
	var far := clampf((Vector2(cell - home.cell) / region.size).length() * 1.1 - 0.08, 0.0, 1.0)
	return roundi(lerpf(region.levels.x, region.levels.y, far))


func settlement_of(region: RegionData) -> Site:
	for site in sites:
		if site.region == region and site.is_settlement():
			return site
	return null


func nearest_settlement(cell: Vector2i, from: Site = null) -> Site:
	var best: Site = null
	for site in sites:
		if site.is_settlement() and (from == null or _can_join(site, from)) and (best == null
				or site.cell.distance_squared_to(cell) < best.cell.distance_squared_to(cell)):
			best = site
	return best


func lair_of(region: RegionData) -> Site:
	for site in sites:
		if site.region == region and site.kind == Site.Kind.LAIR:
			return site
	return null


## Roads do not cross the open sea.
func _can_join(a: Site, b: Site) -> bool:
	return _lands[a.region.tier] == _lands[b.region.tier]


func harbors() -> Array[Site]:
	return sites.filter(func(site: Site) -> bool: return site.has_harbor)


func outposts() -> Array[Site]:
	return sites.filter(func(site: Site) -> bool: return site.kind == Site.Kind.OUTPOST)


func stamps_in(chunk: Vector2i) -> PackedVector3Array:
	return _stamps.get(chunk, PackedVector3Array())


func _add_site(title: String, kind: Site.Kind, region: RegionData, cell: Vector2i) -> Site:
	var site := Site.new()
	site.title = title
	site.kind = kind
	site.region = region
	site.cell = cell
	sites.append(site)
	return site


func _place_settlements() -> void:
	for region in regions:
		for settlement in region.settlements:
			var kind := settlement.kind()
			var wanted := Vector2i(_unbend(Vector2(region.center) + settlement.place * region.size))
			var site := _add_site(settlement.title, kind, region,
					_dry_spot(wanted, region, Site.SIZES[kind], settlement.has_harbor))
			site.has_harbor = settlement.has_harbor
	_add_site("Cave mouth", Site.Kind.CAVE, regions[0], CAVE_MOUTH)


## The closest place to `wanted` with mostly open ground around it.
func _dry_spot(wanted: Vector2i, region: RegionData, radius: float, by_sea := false) -> Vector2i:
	var best := wanted
	var best_score := -INF
	for i in 110:
		# A spiral, so closer spots come first.
		var cell := wanted + Vector2i(Vector2.from_angle(i * 2.4) * i * 1.8)
		var score := -i * 0.05
		if _crowded(cell, radius):
			continue
		if terrain(cell.x, cell.y).y == Ground.WATER:
			score -= 6.0
		for step in 12:
			var ground := terrain(cell.x + cos(step * TAU / 12.0) * radius, cell.y + sin(step * TAU / 12.0) * radius)
			score += 1.0 if areas[ground.x].region == region and not Ground.is_solid(ground.y) else -1.0
			if by_sea and step % 2 == 0:
				var further := terrain(cell.x + cos(step * TAU / 12.0) * radius * 1.7, cell.y + sin(step * TAU / 12.0) * radius * 1.7)
				score += 1.2 if further.y == Ground.WATER else 0.0
		if score > best_score:
			best_score = score
			best = cell
	return best


## Too close to another site.
func _crowded(cell: Vector2i, radius: float) -> bool:
	for site in sites:
		if Vector2(site.cell).distance_to(cell) < site.size() * 1.25 + radius * 1.25 + 8.0:
			return true
	return false


## Every stronghold watches over one of the areas.
func _place_outposts() -> void:
	for region in regions:
		for i in region.outposts:
			@warning_ignore("integer_division")
			var area := region.areas[(i * region.areas.size() / region.outposts + 1) % region.areas.size()]
			var spot := Vector2i.MAX
			for attempt in 60:
				var cell := Vector2i(middles[area.index] + Vector2.from_angle(_random.randf() * TAU) * _random.randf() * (30.0 + attempt * 2.0))
				var ground := terrain(cell.x, cell.y)
				if areas[ground.x].region == region and Ground.is_open(ground.y) and not _crowded(cell, Site.SIZES[Site.Kind.OUTPOST]):
					spot = cell
					break
			if spot != Vector2i.MAX:
				_add_site("%s %s" % [area.title, OUTPOST_NAMES[i % OUTPOST_NAMES.size()]], Site.Kind.OUTPOST, region, spot)


func _place_lairs_and_ruins() -> void:
	for region in regions:
		var lair := _lonely_spot(region, 40, 1.0)
		_add_site("Lair of %s" % region.boss.display_name, Site.Kind.LAIR, region, lair)
		for i in RUINS_PER_REGION:
			_add_site("Old ruins", Site.Kind.RUIN, region, _lonely_spot(region, 14, 0.4))


## Tries random spots and keeps the one furthest from everything else.
## `reach` limits how much distance counts, so not all end up at the border.
func _lonely_spot(region: RegionData, tries: int, reach: float) -> Vector2i:
	var best := Vector2i(middles[region.areas[0].index])
	var best_distance := -1.0
	for i in tries:
		var cell := Vector2i(_unbend(Vector2(region.center) + Vector2.from_angle(_random.randf() * TAU)
				* sqrt(_random.randf()) * 0.8 * region.size))
		var ground := terrain(cell.x, cell.y)
		if areas[ground.x].region != region or not Ground.is_open(ground.y):
			continue
		var distance := INF
		for site in sites:
			distance = minf(distance, Vector2(site.cell).distance_to(cell) - site.size())
		distance = minf(distance, region.size.x * reach)
		if distance > best_distance:
			best_distance = distance
			best = cell
	return best


func _build_roads() -> void:
	var grid := _road_grid()
	var hubs: Array[Site] = sites.filter(func(site: Site) -> bool: return site.is_settlement() or site.kind == Site.Kind.CAVE)
	# Two hubs are joined when no third one is closer to both. That gives a
	# connected net with a few loops and no needless roads.
	for i in hubs.size():
		for j in range(i + 1, hubs.size()):
			if not _can_join(hubs[i], hubs[j]):
				continue
			var length := hubs[i].cell.distance_squared_to(hubs[j].cell)
			var joined := true
			for other in hubs:
				if _can_join(other, hubs[i]) and other.cell.distance_squared_to(hubs[i].cell) < length \
						and other.cell.distance_squared_to(hubs[j].cell) < length:
					joined = false
					break
			if joined:
				_join(grid, hubs[i], hubs[j], 1.7)
				if hubs[i].region != hubs[j].region and hubs[j].region not in neighbors[hubs[i].region]:
					neighbors[hubs[i].region].append(hubs[j].region)
					neighbors[hubs[j].region].append(hubs[i].region)
	for site in sites:
		if site.kind == Site.Kind.LAIR or site.kind == Site.Kind.RUIN or site.kind == Site.Kind.OUTPOST:
			_join(grid, site, nearest_settlement(site.cell, site), 1.0)
	_open_sites()
	for site in sites:
		if site.is_settlement():
			_build_streets(site)


## Roads prefer open land, but may cross rivers and cut through rock.
func _road_grid() -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	@warning_ignore("integer_division")
	grid.region = Rect2i(Vector2i.ZERO, BOUNDS.size / ROAD_STEP)
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var cave := CAVE_RECT.grow(16)
	for y in grid.region.size.y:
		for x in grid.region.size.x:
			var cell := BOUNDS.position + Vector2i(x, y) * ROAD_STEP
			var cost := 1.0 + _random.randf() * 0.8
			match int(_samples[y][x].y):
				Ground.WATER: cost = 9.0
				Ground.ROCK: cost = 4.0
			grid.set_point_weight_scale(Vector2i(x, y), cost)
			if cave.has_point(cell) and cell.x < CAVE_RECT.end.x:
				grid.set_point_solid(Vector2i(x, y))
	return grid


func _join(grid: AStarGrid2D, from: Site, to: Site, width: float) -> void:
	@warning_ignore("integer_division")
	var path := grid.get_point_path((from.cell - BOUNDS.position) / ROAD_STEP, (to.cell - BOUNDS.position) / ROAD_STEP)
	var line := PackedVector2Array([from.cell])
	for i in range(1, path.size() - 1):
		var at := path[i] * ROAD_STEP + Vector2(BOUNDS.position)
		line.append(at + Vector2(_random.randf_range(-5, 5), _random.randf_range(-5, 5)))
	line.append(to.cell)
	line = _smooth(_smooth(line))
	roads.append(line)
	road_widths.append(maxf(width, ROAD_CLEAR))
	_stamp(line, width, ROAD_CLEAR)


## Roads also cross places on their way to others, and stay open there too.
func _open_sites() -> void:
	for i in roads.size():
		var box := Rect2(roads[i][0], Vector2.ZERO)
		for point in roads[i]:
			box = box.expand(point)
		for site in sites:
			if box.grow(site.size() * 1.7).has_point(site.cell):
				site.open_for(roads[i], road_widths[i])


## Cuts every corner, which turns a jagged line into a curve.
static func _smooth(line: PackedVector2Array) -> PackedVector2Array:
	var smooth := PackedVector2Array([line[0]])
	for i in line.size() - 1:
		smooth.append(line[i].lerp(line[i + 1], 0.25))
		smooth.append(line[i].lerp(line[i + 1], 0.75))
	smooth.append(line[line.size() - 1])
	return smooth


## A plaza, a winding ring street, and alleys from the plaza outward.
func _build_streets(site: Site) -> void:
	var center := Vector2(site.cell)
	var rings: Array[float] = [0.6]
	if site.kind == Site.Kind.CITY:
		rings = [0.45, 0.78]
	for share in rings:
		var ring := PackedVector2Array()
		for i in 49:
			var angle := i * TAU / 48.0
			ring.append(center + Vector2.from_angle(angle) * site.edge(angle) * (share + 0.05 * sin(angle * 4.0 + share * 9.0)))
		_add_street(site, ring, 1.0)
	var alleys := {Site.Kind.VILLAGE: 2, Site.Kind.TOWN: 4, Site.Kind.CITY: 7}[site.kind] as int
	for i in alleys:
		var angle := (i + _random.randf() * 0.6) * TAU / alleys
		var alley := PackedVector2Array()
		for step in 7:
			var way := step / 6.0
			alley.append(center + Vector2.from_angle(angle + sin(way * PI) * 0.35) * site.edge(angle) * way * 0.86)
		_add_street(site, _smooth(alley), 0.9)
	_stamp(PackedVector2Array([center, center]), site.plaza())


func _add_street(site: Site, line: PackedVector2Array, width: float) -> void:
	site.streets.append(line)
	_stamp(line, width)


func _stamp(line: PackedVector2Array, half_width: float, at_least := 0.0) -> void:
	for i in line.size() - 1:
		var steps := maxi(ceili(line[i].distance_to(line[i + 1])), 1)
		for step in steps:
			var at := line[i].lerp(line[i + 1], float(step) / steps)
			var wide := maxf(half_width + 0.35 * _patch.get_noise_2d(at.x * 6.0, at.y * 6.0), at_least)
			var from := ((at - Vector2.ONE * (wide + ChunkPlan.PAD)) / ChunkPlan.SIZE).floor()
			var to := ((at + Vector2.ONE * (wide + ChunkPlan.PAD)) / ChunkPlan.SIZE).floor()
			for y in range(int(from.y), int(to.y) + 1):
				for x in range(int(from.x), int(to.x) + 1):
					var chunk := Vector2i(x, y)
					if not _stamps.has(chunk):
						_stamps[chunk] = PackedVector3Array()
					_stamps[chunk].append(Vector3(at.x, at.y, wide))
