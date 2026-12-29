class_name Forest
extends TileMapLayer
## Fills the forest area with grass, a path, trees and enemies that come back.

const ENEMY_SCENE := preload("res://enemies/enemy.tscn")
const GRASS := Vector2i(0, 0)
const PATH := Vector2i(1, 0)
const EDGE := Vector2i(2, 0)

var entrance := Vector2.ZERO

var _player: Player
var _random := RandomNumberGenerator.new()
var _trees: Array[ForestTree] = []


func build(player: Player, dungeon: Dungeon) -> void:
	_player = player
	_random.seed = ForestSettings.SEED
	tile_set = FlatTiles.create([ForestSettings.GRASS_COLOR,
			ForestSettings.PATH_COLOR, ForestSettings.EDGE_COLOR], [2])
	entrance = map_to_local(ForestSettings.ENTRANCE)
	_lay_ground(dungeon)
	_plant_trees()
	_place_enemies()


func contains(point: Vector2) -> bool:
	return ForestSettings.AREA.has_point(local_to_map(point))


func _lay_ground(dungeon: Dungeon) -> void:
	var area := ForestSettings.AREA
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var cell := Vector2i(x, y)
			var tile := PATH if _is_path(cell) else GRASS
			if _is_edge(cell) and not dungeon.has_tile(cell + Vector2i.LEFT):
				tile = EDGE
			set_cell(cell, 0, tile)


func _is_edge(cell: Vector2i) -> bool:
	return not ForestSettings.AREA.grow(-1).has_point(cell)


## A winding path from the gate to the far side.
func _is_path(cell: Vector2i) -> bool:
	var along := cell.x - ForestSettings.AREA.position.x
	var middle := ForestSettings.ENTRANCE.y + sin(along * 0.09) * minf(along * 0.3, 12.0)
	return absf(cell.y - middle) <= 1.2


func _plant_trees() -> void:
	var area := ForestSettings.AREA.grow(-2)
	for y in range(area.position.y, area.end.y, ForestSettings.TREE_SPACING):
		for x in range(area.position.x, area.end.x, ForestSettings.TREE_SPACING):
			# Always roll the same number of times, so one change does not shuffle the rest.
			var grows := _random.randf() < ForestSettings.TREE_CHANCE
			var offset := Vector2(_random.randf_range(-12, 12), _random.randf_range(-12, 12))
			var radius := _random.randf_range(8.0, 13.0)
			var at := map_to_local(Vector2i(x, y)) + offset
			if grows and _is_open_ground(at, radius):
				var tree := ForestTree.new()
				tree.radius = radius
				tree.position = at
				add_child(tree)
				_trees.append(tree)


func _is_open_ground(at: Vector2, radius: float) -> bool:
	if at.distance_to(entrance) < ForestSettings.CLEARING * FlatTiles.SIZE:
		return false
	for offset in [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		if _is_path(local_to_map(at + offset * radius)):
			return false
	return true


func _place_enemies() -> void:
	var area := ForestSettings.AREA.grow(-3)
	var placed := 0
	while placed < ForestSettings.ENEMY_COUNT:
		var cell := Vector2i(_random.randi_range(area.position.x, area.end.x - 1),
				_random.randi_range(area.position.y, area.end.y - 1))
		var distance := Vector2(cell).distance_to(ForestSettings.ENTRANCE)
		if distance < ForestSettings.SAFE_DISTANCE or _touches_tree(map_to_local(cell)):
			continue
		_spawn(_enemy_for(distance), map_to_local(cell))
		placed += 1


func _touches_tree(at: Vector2) -> bool:
	for tree in _trees:
		if tree.position.distance_to(at) < tree.radius + 8.0:
			return true
	return false


func _enemy_for(distance: float) -> EnemyData:
	var allowed: Array[EnemyData] = []
	for entry in ForestSettings.ENEMIES:
		if distance >= entry.from:
			allowed.append(entry.data)
	return allowed[_random.randi_range(0, allowed.size() - 1)]


func _spawn(data: EnemyData, at: Vector2) -> void:
	var enemy: Enemy = ENEMY_SCENE.instantiate()
	enemy.data = data
	enemy.player = _player
	enemy.position = at
	enemy.died.connect(_respawn_later.bind(data, at, ForestSettings.RESPAWN_SECONDS))
	add_child(enemy)


func _respawn_later(data: EnemyData, at: Vector2, seconds: float) -> void:
	get_tree().create_timer(seconds, false).timeout.connect(_respawn.bind(data, at))


func _respawn(data: EnemyData, at: Vector2) -> void:
	if _player.global_position.distance_to(at) < ForestSettings.RESPAWN_CLEARANCE:
		_respawn_later(data, at, 3.0)
	else:
		_spawn(data, at)
