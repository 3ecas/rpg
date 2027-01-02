class_name WayFinder
## Finds ways around walls, trees, rocks and water, for everybody who walks. It
## looks at the real bodies of things, so whatever is added to the world counts.

## Things can fall, grow back and load, so what it knows gets old this fast.
const REMEMBER_MSEC := 2000
## Tiles around the way in which it looks for a way around.
const LOOKS_AROUND := 9
## How many ways creatures may look for in one step of the rules. The others
## wait for the next one, so a big fight does not make the game stutter.
const SEARCHES := 3

## Width in pixels -> tile -> if somebody that wide does not fit there.
static var _blocked: Dictionary[int, Dictionary] = {}
static var _forget_at := 0
static var _step := -1
static var _left := SEARCHES
static var _shape := CircleShape2D.new()


static func forget() -> void:
	_blocked.clear()


## For creatures: if there is still time for a search in this step.
static func may_search() -> bool:
	var step := Engine.get_physics_frames()
	if step != _step:
		_step = step
		_left = SEARCHES
	_left -= 1
	return _left >= 0


## If nothing stands on the straight line.
static func is_free(space: PhysicsDirectSpaceState2D, from: Vector2, to: Vector2, width: float) -> bool:
	var query := _query(from, width)
	query.motion = to - from
	return space.cast_motion(query)[0] >= 1.0


static func _query(at: Vector2, width: float) -> PhysicsShapeQueryParameters2D:
	_shape.radius = width
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = _shape
	query.transform = Transform2D(0.0, at)
	query.collision_mask = Player.WORLD_MASK
	return query


## The shortest way over the tiles, or as close to the goal as it gets. Every
## point is a corner to walk to. Width is half the body, in pixels.
static func find(space: PhysicsDirectSpaceState2D, from: Vector2, goal: Vector2, width: float) -> PackedVector2Array:
	if Time.get_ticks_msec() > _forget_at:
		_forget_at = Time.get_ticks_msec() + REMEMBER_MSEC
		_blocked.clear()
	var known: Dictionary = _blocked.get_or_add(roundi(width), {})
	var start := Vector2i((from / FlatTiles.SIZE).floor())
	var end := Vector2i((goal / FlatTiles.SIZE).floor())
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(start, Vector2i.ONE).merge(Rect2i(end, Vector2i.ONE)).grow(LOOKS_AROUND)
	grid.cell_size = Vector2.ONE * FlatTiles.SIZE
	grid.offset = grid.cell_size / 2.0
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var query := _query(from, width)
	for y in range(grid.region.position.y, grid.region.end.y):
		for x in range(grid.region.position.x, grid.region.end.x):
			var tile := Vector2i(x, y)
			if not known.has(tile):
				query.transform.origin = (Vector2(tile) + Vector2(0.5, 0.5)) * FlatTiles.SIZE
				known[tile] = not space.intersect_shape(query, 1).is_empty()
			if known[tile]:
				grid.set_point_solid(tile)
	# There may be room right there, even when the middle of the tile is taken.
	query.transform.origin = goal
	var has_room := space.intersect_shape(query, 1).is_empty()
	var tiles := PackedVector2Array()
	var starts := _doors(space, grid, from, width) if known[start] else [start]
	var ends := _doors(space, grid, goal, width) if known[end] and has_room else [end]
	for last: Vector2i in ends:
		var found := _shortest(grid, starts, last)
		if not found.is_empty() and (tiles.is_empty() or _length(from, found, goal) < _length(from, tiles, goal)):
			tiles = found
	if tiles.is_empty():
		return PackedVector2Array()
	if Vector2i((tiles[-1] / FlatTiles.SIZE).floor()) in ends and has_room:
		tiles.append(goal)
	tiles.insert(0, from)
	# Leaves out every corner that can be cut.
	var way := PackedVector2Array()
	var last := from
	for i in range(1, tiles.size()):
		if i + 1 == tiles.size() or not is_free(space, last, tiles[i + 1], width):
			last = tiles[i]
			way.append(last)
	return way


## The free tiles around a spot that can be walked to from there. When the middle
## of its own tile is taken, a wall can stand between the spot and the others.
static func _doors(space: PhysicsDirectSpaceState2D, grid: AStarGrid2D, spot: Vector2, width: float) -> Array:
	var tile := Vector2i((spot / FlatTiles.SIZE).floor())
	var doors := []
	for y in range(-1, 2):
		for x in range(-1, 2):
			var near := tile + Vector2i(x, y)
			if not grid.is_point_solid(near) and is_free(space, spot, grid.get_point_position(near), width):
				doors.append(near)
	return doors if not doors.is_empty() else [tile]


static func _shortest(grid: AStarGrid2D, starts: Array, end: Vector2i) -> PackedVector2Array:
	var best := PackedVector2Array()
	for start: Vector2i in starts:
		# Something may have been built around it. It can still try to get out.
		var was_solid := grid.is_point_solid(start)
		grid.set_point_solid(start, false)
		var found := grid.get_point_path(start, end, true)
		grid.set_point_solid(start, was_solid)
		var goal := grid.get_point_position(end)
		if not found.is_empty() and (best.is_empty() or _length(found[0], found, goal) < _length(best[0], best, goal)):
			best = found
	return best


## Ways that do not get there count as much longer.
static func _length(from: Vector2, way: PackedVector2Array, goal: Vector2) -> float:
	var length := from.distance_to(way[0]) + way[-1].distance_to(goal) * 10.0
	for i in range(1, way.size()):
		length += way[i - 1].distance_to(way[i])
	return length
