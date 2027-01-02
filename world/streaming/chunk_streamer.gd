class_name ChunkStreamer
extends Node2D
## Keeps the part of the world around the player loaded. Plans are made on
## worker threads, and at most one chunk per frame is turned into nodes.

## Chunks are 512 pixels wide, so the next one is always ready before it shows.
const LOAD_DISTANCE := 1
const KEEP_DISTANCE := 2

var ledger := Ledger.new()

var _war: War
var _map: WorldMap
var _cave: PackedByteArray
var _player: Player
var _tiles: TileSet
var _chunks: Dictionary[Vector2i, Chunk] = {}
var _tasks: Dictionary[Vector2i, int] = {}
var _finished: Dictionary[Vector2i, ChunkPlan] = {}
var _lock := Mutex.new()


func _ready() -> void:
	y_sort_enabled = true


func setup(map: WorldMap, cave: PackedByteArray, player: Player, war: War) -> void:
	_war = war
	_map = map
	_cave = cave
	_player = player
	_tiles = FlatTiles.create()


static func chunk_at(point: Vector2) -> Vector2i:
	return Vector2i((point / (ChunkPlan.SIZE * FlatTiles.SIZE)).floor())


func loaded() -> Array[Chunk]:
	return _chunks.values()


## Loads everything around a point at once, for starting and teleporting.
func load_around(point: Vector2) -> void:
	var middle := chunk_at(point)
	_request_around(middle)
	for at: Vector2i in _tasks.keys():
		if _distance(at, middle) <= LOAD_DISTANCE:
			_finish(at)
			_build(at, true)
	_unload_far(middle)


## False in water and inside rock.
func is_open_at(point: Vector2) -> bool:
	var plan := ChunkPlan.new(_map, _cave, chunk_at(point))
	return not Ground.is_solid(plan.ground_at(Vector2i((point / FlatTiles.SIZE).floor())))


func _physics_process(delta: float) -> void:
	ledger.now += delta
	var middle := chunk_at(_player.global_position)
	_request_around(middle)
	for at: Vector2i in _tasks.keys():
		if WorkerThreadPool.is_task_completed(_tasks[at]):
			_finish(at)
			_build(at, false)
			break
	_unload_far(middle)


func _exit_tree() -> void:
	for at: Vector2i in _tasks.keys():
		_finish(at)


static func _distance(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


func _request_around(middle: Vector2i) -> void:
	for y in range(-LOAD_DISTANCE, LOAD_DISTANCE + 1):
		for x in range(-LOAD_DISTANCE, LOAD_DISTANCE + 1):
			var at := middle + Vector2i(x, y)
			if not _chunks.has(at) and not _tasks.has(at):
				_tasks[at] = WorkerThreadPool.add_task(_plan.bind(at), true)


func _plan(at: Vector2i) -> void:
	var plan := ChunkPlan.new(_map, _cave, at)
	_lock.lock()
	_finished[at] = plan
	_lock.unlock()


func _finish(at: Vector2i) -> void:
	WorkerThreadPool.wait_for_task_completion(_tasks[at])
	_tasks.erase(at)


func _build(at: Vector2i, at_once: bool) -> void:
	_lock.lock()
	var plan := _finished[at]
	_finished.erase(at)
	_lock.unlock()
	var chunk := Chunk.new()
	add_child(chunk)
	chunk.build(plan, _tiles, _player, ledger, _war, at_once)
	_chunks[at] = chunk


func _unload_far(middle: Vector2i) -> void:
	for at: Vector2i in _chunks.keys():
		if _distance(at, middle) > KEEP_DISTANCE:
			_chunks[at].queue_free()
			_chunks.erase(at)
