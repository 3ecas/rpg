class_name GroundShape
## Works out the surface of a chunk: rock rises to cliffs and water lies in beds.
## Everything one can walk on stays at height 0. Runs on a worker thread.

## Points per tile, along each side.
const FINE := 2
const ACROSS := ChunkPlan.SIZE * FINE + 1
const WIDE := ChunkPlan.WIDTH
const CLIFF := 1.15
const HILL := 1.15
const BED := -0.95
const WATER_LEVEL := -0.2


## The arrays of a mesh, from the first tile of the chunk on.
static func build(plan: ChunkPlan) -> Array:
	var points := PackedVector3Array()
	points.resize(ACROSS * ACROSS)
	var start := plan.origin()
	# How much each tile rises and sinks: 1 for rock, -1 for water.
	var kinds := PackedInt32Array()
	kinds.resize(WIDE * WIDE)
	var is_flat := true
	for i in kinds.size():
		var kind := plan.ground[i]
		kinds[i] = 1 if kind == Ground.ROCK or kind == Ground.ROCK_EDGE else -1 if kind == Ground.WATER or kind == Ground.WATER_EDGE else 0
		is_flat = is_flat and kinds[i] == 0
	if is_flat:
		return _plane()
	for row in ACROSS:
		for column in ACROSS:
			var local := Vector2(column, row) / FINE
			points[row * ACROSS + column] = Vector3(local.x, _height(kinds, local, Vector2(start) + local), local.y)
	return _surface(points, ACROSS)


static func _height(kinds: PackedInt32Array, local: Vector2, world: Vector2) -> float:
	var middle := Vector2i(local.floor()) + Vector2i(ChunkPlan.PAD, ChunkPlan.PAD)
	var at := middle.y * WIDE + middle.x
	var kind := kinds[at]
	# Most points lie in the middle of one kind.
	var is_plain := true
	for y: int in [-WIDE, 0, WIDE]:
		is_plain = is_plain and kinds[at + y - 1] == kind and kinds[at + y] == kind and kinds[at + y + 1] == kind
	if is_plain and kind == 0:
		return 0.0
	if is_plain and kind == -1:
		return BED
	var p := local + Vector2(ChunkPlan.PAD, ChunkPlan.PAD) + (Vector2(_noise(world * 0.8), _noise(world * 0.8 + Vector2(37, 37))) - Vector2(0.5, 0.5)) * 0.55
	var cell := Vector2i(p.floor())
	var f := p - Vector2(cell)
	var across := [0.5 * (1.0 - f.x) * (1.0 - f.x), 0.5 + f.x * (1.0 - f.x), 0.5 * f.x * f.x]
	var down := [0.5 * (1.0 - f.y) * (1.0 - f.y), 0.5 + f.y * (1.0 - f.y), 0.5 * f.y * f.y]
	var rock := 0.0
	var water := 0.0
	for y in 3:
		for x in 3:
			var near := kinds[(cell.y + y - 1) * WIDE + cell.x + x - 1]
			if near == 1:
				rock += across[x] * down[y]
			elif near == -1:
				water += across[x] * down[y]
	if water > 0.48:
		return BED * smoothstep(0.48, 0.86, water)
	if rock < 0.44:
		return 0.0
	var high := smoothstep(0.44, 0.74, rock) * (CLIFF + 0.5 * _noise(world * 0.45 + Vector2(9, 3)))
	# Further in it goes on rising.
	var corner := Vector2i(local.round()) + Vector2i(ChunkPlan.PAD, ChunkPlan.PAD)
	var inner := 0
	for y in range(-2, 2):
		for x in range(-2, 2):
			inner += 1 if kinds[clampi(corner.y + y, 0, WIDE - 1) * WIDE + clampi(corner.x + x, 0, WIDE - 1)] == 1 else 0
	high += HILL * maxf(inner / 16.0 - 0.6, 0.0) / 0.4 * _noise(world * 0.21 + Vector2(70, 7))
	# Uneven, so the light catches every face.
	return high + (_random(Vector2i((world * FINE).round())) - 0.5) * 0.34 * smoothstep(0.6, 0.9, rock)


static func _plane() -> Array:
	var side := float(ChunkPlan.SIZE)
	return _surface(PackedVector3Array([Vector3.ZERO, Vector3(side, 0, 0), Vector3(0, 0, side), Vector3(side, 0, side)]), 2)


static func _surface(points: PackedVector3Array, wide: int) -> Array:
	var order := PackedInt32Array()
	order.resize((wide - 1) * (wide - 1) * 6)
	var next := 0
	for row in wide - 1:
		for column in wide - 1:
			var at := row * wide + column
			# The two halves lie along the steeper way, which keeps the edges clean.
			var corners := [at, at + 1, at + wide, at + 1, at + wide + 1, at + wide]
			if absf(points[at].y - points[at + wide + 1].y) < absf(points[at + 1].y - points[at + wide].y):
				corners = [at, at + 1, at + wide + 1, at, at + wide + 1, at + wide]
			for corner: int in corners:
				order[next] = corner
				next += 1
	var up := PackedVector3Array()
	up.resize(points.size())
	up.fill(Vector3.UP)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = up
	arrays[Mesh.ARRAY_INDEX] = order
	return arrays


## The same numbers as in tiles.gdshaderinc.
static func _random(at: Vector2i) -> float:
	var mixed := ((at.x & 0xFFFFFFFF) * 1597334677 & 0xFFFFFFFF) ^ ((at.y & 0xFFFFFFFF) * 3812015801 & 0xFFFFFFFF)
	mixed = (mixed ^ (mixed >> 15)) * 2246822519 & 0xFFFFFFFF
	mixed ^= mixed >> 13
	return (mixed & 65535) / 65535.0


static func _noise(at: Vector2) -> float:
	var cell := Vector2i(at.floor())
	var f := at - at.floor()
	f = f * f * (Vector2(3, 3) - 2.0 * f)
	return lerpf(lerpf(_random(cell), _random(cell + Vector2i(1, 0)), f.x), lerpf(_random(cell + Vector2i(0, 1)), _random(cell + Vector2i(1, 1)), f.x), f.y)
