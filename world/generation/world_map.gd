class_name WorldMap
extends RefCounted
## The plan of the whole world. Everything is a function of a tile position, so
## any part can be worked out at any time, in any order and on any thread.
## After _init nothing in here changes.

## Same number, same world.
const SEED := 7
const BOUNDS := Rect2i(-420, -1420, 2740, 2580)
const CAVE_RECT := Rect2i(0, 0, 52, 26)
const CAVE_MOUTH := Vector2i(59, 19)
## Roads are searched on a coarse grid of this many tiles.
const ROAD_STEP := 16
## Places without a settlement in each region.
const RUINS_PER_REGION := 4

var regions: Array[RegionData]
var sites: Array[Site] = []
## For drawing the map.
var roads: Array[PackedVector2Array] = []

var _random := RandomNumberGenerator.new()
var _centers := PackedVector2Array()
var _scales := PackedVector2Array()
var _warp_x := _noise(1, 0.006, 3)
var _warp_y := _noise(2, 0.006, 3)
var _coast := _noise(3, 0.008, 4)
var _river := _noise(4, 0.0035, 3)
var _ridge := _noise(5, 0.022, 3)
var _patch := _noise(6, 0.03, 2)
var _forest := _noise(7, 0.014, 2)
## Road stamps by chunk: x and y in tiles, z is half the width.
var _stamps: Dictionary[Vector2i, PackedVector3Array] = {}


func _init() -> void:
	_random.seed = SEED
	regions = Regions.all()
	for region in regions:
		_centers.append(Vector2(region.center))
		_scales.append(Vector2.ONE / region.size)
	_place_settlements()
	_place_lairs_and_ruins()
	_build_roads()


static func _noise(number: int, frequency: float, octaves: int) -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = SEED * 100 + number
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = frequency
	noise.fractal_octaves = octaves
	return noise


## Natural ground, before sites and roads. x is the region's tier, y the Ground.
func terrain(x: float, y: float) -> Vector2i:
	# Bending the position first makes every border and coast wind about.
	var point := Vector2(x + _warp_x.get_noise_2d(x, y) * 90.0, y + _warp_y.get_noise_2d(x, y) * 90.0)
	var tier := 0
	var nearest := INF
	for i in _centers.size():
		var distance := ((point - _centers[i]) * _scales[i]).length_squared()
		if distance < nearest:
			nearest = distance
			tier = i
	var region := regions[tier]
	var land := 1.06 + _coast.get_noise_2d(x, y) * 0.3 - sqrt(nearest)
	if land < -0.3:
		# The open sea looks the same everywhere.
		return Vector2i(0, Ground.WATER)
	if land < 0.0:
		return Vector2i(tier, Ground.WATER)
	if land < 0.03:
		return Vector2i(tier, Ground.SHORE)
	# A river follows the line where this noise changes sign.
	var river := absf(_river.get_noise_2d(x, y))
	if river < region.rivers * 0.014:
		return Vector2i(tier, Ground.WATER)
	if river < region.rivers * 0.014 + 0.005:
		return Vector2i(tier, Ground.SHORE)
	if _ridge.get_noise_2d(x, y) > 0.62 - region.cliffs * 0.85:
		return Vector2i(tier, Ground.ROCK)
	return Vector2i(tier, Ground.GRASS_DARK if _patch.get_noise_2d(x, y) > 0.1 else Ground.GRASS)


## How thick the woods are here, from 0 to 1.
func forest(x: float, y: float) -> float:
	return clampf(0.5 + _forest.get_noise_2d(x, y) * 1.6, 0.0, 1.0)


func region_at(cell: Vector2i) -> RegionData:
	return regions[terrain(cell.x, cell.y).x]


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


func nearest_settlement(cell: Vector2i) -> Site:
	var best: Site = null
	for site in sites:
		if site.is_settlement() and (best == null
				or site.cell.distance_squared_to(cell) < best.cell.distance_squared_to(cell)):
			best = site
	return best


func lair_of(region: RegionData) -> Site:
	for site in sites:
		if site.region == region and site.kind == Site.Kind.LAIR:
			return site
	return null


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
		for row: Array in region.settlements:
			var kind: Site.Kind = {&"village": Site.Kind.VILLAGE, &"town": Site.Kind.TOWN, &"city": Site.Kind.CITY}[row[1]]
			var wanted := region.center + Vector2i(row[2] * region.size)
			_add_site(row[0], kind, region, _dry_spot(wanted, region, Site.SIZES[kind]))
	_add_site("Cave mouth", Site.Kind.CAVE, regions[0], CAVE_MOUTH)


## The closest place to `wanted` with mostly open ground around it.
func _dry_spot(wanted: Vector2i, region: RegionData, radius: float) -> Vector2i:
	var best := wanted
	var best_score := -INF
	for i in 60:
		# A spiral, so closer spots come first.
		var cell := wanted + Vector2i(Vector2.from_angle(i * 2.4) * i * 1.8)
		var score := -i * 0.05
		for step in 12:
			var ground := terrain(cell.x + cos(step * TAU / 12.0) * radius, cell.y + sin(step * TAU / 12.0) * radius)
			score += 1.0 if ground.x == region.tier and not Ground.is_solid(ground.y) else -1.0
		if score > best_score:
			best_score = score
			best = cell
	return best


func _place_lairs_and_ruins() -> void:
	for region in regions:
		var lair := _lonely_spot(region, 40, 1.0)
		_add_site("Lair of %s" % region.boss.display_name, Site.Kind.LAIR, region, lair)
		for i in RUINS_PER_REGION:
			_add_site("Old ruins", Site.Kind.RUIN, region, _lonely_spot(region, 14, 0.4))


## Tries random spots and keeps the one furthest from everything else.
## `reach` limits how much distance counts, so not all end up at the border.
func _lonely_spot(region: RegionData, tries: int, reach: float) -> Vector2i:
	var best := region.center
	var best_distance := -1.0
	for i in tries:
		var cell := region.center + Vector2i(Vector2.from_angle(_random.randf() * TAU)
				* sqrt(_random.randf()) * 0.8 * region.size)
		var ground := terrain(cell.x, cell.y)
		if ground.x != region.tier or not Ground.is_open(ground.y):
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
			var length := hubs[i].cell.distance_squared_to(hubs[j].cell)
			var joined := true
			for other in hubs:
				if other.cell.distance_squared_to(hubs[i].cell) < length \
						and other.cell.distance_squared_to(hubs[j].cell) < length:
					joined = false
					break
			if joined:
				_join(grid, hubs[i], hubs[j], 1.7)
	for site in sites:
		if site.kind == Site.Kind.LAIR or site.kind == Site.Kind.RUIN:
			_join(grid, site, nearest_settlement(site.cell), 1.0)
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
			match terrain(cell.x, cell.y).y:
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
	_stamp(line, width)
	from.gates.append(_leaving(line, from))
	line.reverse()
	to.gates.append(_leaving(line, to))
	for site in [from, to]:
		var inside := PackedVector2Array()
		for point in line:
			# A little further than the edge, so the wall leaves a gate for it.
			if site.depth(point) < 1.3:
				inside.append(point)
		site.streets.append(inside)


## Direction in which a road that starts at a site leaves it.
func _leaving(line: PackedVector2Array, site: Site) -> float:
	for point in line:
		if not site.contains(point):
			return (point - Vector2(site.cell)).angle()
	return 0.0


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


func _stamp(line: PackedVector2Array, half_width: float) -> void:
	for i in line.size() - 1:
		var steps := maxi(ceili(line[i].distance_to(line[i + 1])), 1)
		for step in steps:
			var at := line[i].lerp(line[i + 1], float(step) / steps)
			var wide := half_width + 0.35 * _patch.get_noise_2d(at.x * 6.0, at.y * 6.0)
			var from := ((at - Vector2.ONE * (wide + ChunkPlan.PAD)) / ChunkPlan.SIZE).floor()
			var to := ((at + Vector2.ONE * (wide + ChunkPlan.PAD)) / ChunkPlan.SIZE).floor()
			for y in range(int(from.y), int(to.y) + 1):
				for x in range(int(from.x), int(to.x) + 1):
					var chunk := Vector2i(x, y)
					if not _stamps.has(chunk):
						_stamps[chunk] = PackedVector3Array()
					_stamps[chunk].append(Vector3(at.x, at.y, wide))
