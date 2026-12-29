class_name Dungeon
extends TileMapLayer
## Builds the level from dungeon_map.gd and fills it with objects and enemies.

signal rubble_broken
signal gate_opened

const ENEMY_SCENE := preload("res://enemies/enemy.tscn")
const SLIME := preload("res://enemies/types/slime.tres")
const SKELETON := preload("res://enemies/types/skeleton.tres")
const GUARDIAN := preload("res://enemies/types/guardian.tres")
const PICKAXE := preload("res://items/weapons/pickaxe.tres")
const BREAD := preload("res://items/consumables/bread.tres")
const HEALTH_POTION := preload("res://items/consumables/health_potion.tres")
const FLOOR := Vector2i(0, 0)
const WALL := Vector2i(1, 0)
const FLOOR_COLOR := Color(0.22, 0.22, 0.27)
const WALL_COLOR := Color(0.42, 0.4, 0.48)

var _rows: PackedStringArray
var _gate: Block


func build(player: Player) -> void:
	_rows = DungeonMap.MAP.strip_edges().split("\n")
	tile_set = FlatTiles.create([FLOOR_COLOR, WALL_COLOR], [1])
	for y in _rows.size():
		for x in _rows[y].length():
			var cell := Vector2i(x, y)
			if _is_wall(cell):
				if _touches_floor(cell):
					set_cell(cell, 0, WALL)
			else:
				set_cell(cell, 0, FLOOR)
				_spawn(_rows[y][x], map_to_local(cell), player)


func _spawn(symbol: String, at: Vector2, player: Player) -> void:
	match symbol:
		"P":
			player.position = at
		"K":
			_add_pickup(PICKAXE, at)
		"b":
			_add_pickup(BREAD, at)
		"h":
			_add_pickup(HEALTH_POTION, at)
		"s":
			_add_enemy(SLIME, at, player)
		"k":
			_add_enemy(SKELETON, at, player)
		"B":
			var guardian := _add_enemy(GUARDIAN, at, player)
			guardian.died.connect(func() -> void:
				_gate.open()
				gate_opened.emit())
		"R":
			var rubble := Block.new()
			rubble.broken.connect(rubble_broken.emit)
			_add(rubble, at)
		"G":
			_gate = Block.new()
			_gate.is_gate = true
			_add(_gate, at)
		"1", "2", "3":
			var chest := Chest.new()
			chest.items = ChestLoot.CHESTS[symbol].items.duplicate()
			chest.ability = ChestLoot.CHESTS[symbol].get("ability")
			_add(chest, at)


func _add(node: Node2D, at: Vector2) -> void:
	node.position = at
	add_child(node)


func _add_pickup(item: ItemData, at: Vector2) -> void:
	var pickup := Pickup.new()
	pickup.item = item
	_add(pickup, at)


func _add_enemy(data: EnemyData, at: Vector2, player: Player) -> Enemy:
	var enemy: Enemy = ENEMY_SCENE.instantiate()
	enemy.data = data
	enemy.player = player
	_add(enemy, at)
	return enemy


func has_tile(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) != -1


func _is_wall(cell: Vector2i) -> bool:
	if cell.y < 0 or cell.y >= _rows.size() or cell.x < 0 or cell.x >= _rows[cell.y].length():
		return true
	return _rows[cell.y][cell.x] == "#"


func _touches_floor(cell: Vector2i) -> bool:
	for y in range(-1, 2):
		for x in range(-1, 2):
			if not _is_wall(cell + Vector2i(x, y)):
				return true
	return false
