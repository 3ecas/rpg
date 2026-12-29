class_name Dungeon
extends TileMapLayer
## Builds the level from dungeon_map.gd and fills it with objects and enemies.

signal exit_reached
signal rubble_broken
signal gate_opened

const ENEMY_SCENE := preload("res://enemies/enemy.tscn")
const PICKAXE := preload("res://items/weapons/pickaxe.tres")
const BREAD := preload("res://items/consumables/bread.tres")
const HEALTH_POTION := preload("res://items/consumables/health_potion.tres")

var _rows: PackedStringArray
var _gate: Block


func build(player: Player) -> void:
	_rows = DungeonMap.MAP.strip_edges().split("\n")
	tile_set = PlaceholderTiles.create()
	for y in _rows.size():
		for x in _rows[y].length():
			var cell := Vector2i(x, y)
			if _is_wall(cell):
				if _touches_floor(cell):
					var face := not _is_wall(cell + Vector2i.DOWN)
					set_cell(cell, 0, PlaceholderTiles.WALL_FACE if face else PlaceholderTiles.WALL_TOP)
			else:
				set_cell(cell, 0, PlaceholderTiles.FLOOR_B if (x * 7 + y * 13) % 5 == 0 else PlaceholderTiles.FLOOR_A)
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
			_add_enemy(Enemy.Type.SLIME, at, player)
		"k":
			_add_enemy(Enemy.Type.SKELETON, at, player)
		"B":
			var guardian := _add_enemy(Enemy.Type.GUARDIAN, at, player)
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
		"X":
			var stairs := ExitStairs.new()
			stairs.reached.connect(exit_reached.emit)
			_add(stairs, at)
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


func _add_enemy(type: Enemy.Type, at: Vector2, player: Player) -> Enemy:
	var enemy: Enemy = ENEMY_SCENE.instantiate()
	enemy.type = type
	enemy.player = player
	_add(enemy, at)
	return enemy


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
