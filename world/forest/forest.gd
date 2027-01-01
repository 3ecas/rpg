class_name Forest
extends WorldArea
## Fills the forest with grass, a path to the village, trees, rocks and enemies.

const ENEMY_SCENE := preload("res://enemies/enemy.tscn")
const TREE := preload("res://world/harvest/tree.tres")
const ROCK := preload("res://world/harvest/rock.tres")
const IRON_ROCK := preload("res://world/harvest/iron_rock.tres")
const AXE := preload("res://items/weapons/axe.tres")
const GRASS := Vector2i(0, 0)
const PATH := Vector2i(1, 0)
const EDGE := Vector2i(2, 0)

var _player: Player
var _random := RandomNumberGenerator.new()
var _harvestables: Array[Harvestable] = []


func build(player: Player, neighbours: Array[WorldArea]) -> void:
	_player = player
	_random.seed = ForestSettings.SEED
	area = ForestSettings.AREA
	greeting = "Forest. Follow the path east to the village."
	tile_set = FlatTiles.create([ForestSettings.GRASS_COLOR,
			ForestSettings.PATH_COLOR, ForestSettings.EDGE_COLOR], [2])
	entrance = map_to_local(ForestSettings.ENTRANCE)
	_lay_ground(neighbours)
	_place_harvestables()
	_place_enemies()
	_add_pickup(AXE, map_to_local(ForestSettings.ENTRANCE + Vector2i(3, -3)))


func _lay_ground(neighbours: Array[WorldArea]) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var cell := Vector2i(x, y)
			var tile := PATH if _off_path(cell) <= 1.2 else GRASS
			if not area.grow(-1).has_point(cell) and not _touches(cell, neighbours):
				tile = EDGE
			set_cell(cell, 0, tile)


## Next to the dungeon or village, their own wall is the border.
func _touches(cell: Vector2i, neighbours: Array[WorldArea]) -> bool:
	for neighbour in neighbours:
		if neighbour.has_tile(cell + Vector2i.LEFT) or neighbour.has_tile(cell + Vector2i.RIGHT):
			return true
	return false


## Tiles between a cell and the middle of the winding path. The path starts and
## ends on the entrance row, so it meets both gates.
func _off_path(cell: Vector2i) -> float:
	return absf(cell.y - _path_row(cell.x))


func _path_row(x: int) -> float:
	var along := x - area.position.x
	var bend := minf(minf(along, area.size.x - 1 - along) * 0.3, 14.0)
	return ForestSettings.ENTRANCE.y + sin(along * 0.09) * bend


## Halfway along the path.
func middle() -> Vector2:
	var x := area.get_center().x
	return map_to_local(Vector2i(x, roundi(_path_row(x))))


func _danger(cell: Vector2i) -> float:
	return (cell.x - area.position.x) * ForestSettings.DANGER_ALONG \
			+ _off_path(cell) * ForestSettings.DANGER_OFF_PATH


func _near_gate(at: Vector2, tiles: int) -> bool:
	var exit := map_to_local(Vector2i(area.end.x - 1, ForestSettings.ENTRANCE.y))
	return minf(at.distance_to(entrance), at.distance_to(exit)) < tiles * FlatTiles.SIZE


func _place_harvestables() -> void:
	var inside := area.grow(-2)
	for y in range(inside.position.y, inside.end.y, ForestSettings.SPACING):
		for x in range(inside.position.x, inside.end.x, ForestSettings.SPACING):
			if _random.randf() > ForestSettings.GROW_CHANCE:
				continue
			var data := _pick_harvest(_danger(Vector2i(x, y)))
			var radius := _random.randf_range(data.radius_min, data.radius_max)
			var at := map_to_local(Vector2i(x, y)) \
					+ Vector2(_random.randf_range(-12, 12), _random.randf_range(-12, 12))
			if _is_open_ground(at, radius):
				var harvestable := Harvestable.new()
				harvestable.data = data
				harvestable.radius = radius
				_add(harvestable, at)
				_harvestables.append(harvestable)


func _pick_harvest(danger: float) -> HarvestData:
	var roll := _random.randf()
	if roll < ForestSettings.IRON_SHARE and danger > ForestSettings.IRON_DANGER:
		return IRON_ROCK
	return ROCK if roll < ForestSettings.IRON_SHARE + ForestSettings.ROCK_SHARE else TREE


func _is_open_ground(at: Vector2, radius: float) -> bool:
	if _near_gate(at, ForestSettings.CLEARING):
		return false
	for offset in [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		if get_cell_atlas_coords(local_to_map(at + offset * radius)) == PATH:
			return false
	return true


func _place_enemies() -> void:
	var inside := area.grow(-3)
	var placed := 0
	while placed < ForestSettings.ENEMY_COUNT:
		var cell := Vector2i(_random.randi_range(inside.position.x, inside.end.x - 1),
				_random.randi_range(inside.position.y, inside.end.y - 1))
		var at := map_to_local(cell)
		if _near_gate(at, ForestSettings.SAFE_DISTANCE) or _is_taken(at) \
				or _off_path(cell) < ForestSettings.PATH_CLEARANCE:
			continue
		_spawn(_pick_enemy(_danger(cell)), at)
		placed += 1


func _is_taken(at: Vector2) -> bool:
	for harvestable in _harvestables:
		if harvestable.position.distance_to(at) < harvestable.radius + 8.0:
			return true
	return false


func _pick_enemy(danger: float) -> EnemyData:
	var allowed: Array[EnemyData] = []
	for entry in ForestSettings.ENEMIES:
		if danger >= entry.from and danger <= entry.to:
			allowed.append(entry.data)
	return allowed[_random.randi_range(0, allowed.size() - 1)]


func _spawn(data: EnemyData, at: Vector2) -> void:
	var enemy: Enemy = ENEMY_SCENE.instantiate()
	enemy.data = data
	enemy.player = _player
	enemy.died.connect(_respawn_later.bind(data, at, ForestSettings.RESPAWN_SECONDS))
	_add(enemy, at)


func _respawn_later(data: EnemyData, at: Vector2, seconds: float) -> void:
	get_tree().create_timer(seconds, false).timeout.connect(_respawn.bind(data, at))


func _respawn(data: EnemyData, at: Vector2) -> void:
	if View.shows(self, at):
		_respawn_later(data, at, 3.0)
	else:
		_spawn(data, at)
