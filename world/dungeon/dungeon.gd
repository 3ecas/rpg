class_name Dungeon
extends TileMapLayer
## Builds the level from dungeon_map.gd and fills it with objects and enemies.
## Its tiles only block the way, world/ground/ shows the floor and the walls.

signal rubble_broken
signal gate_opened

const SLIME := preload("res://data/enemies/cave/slime.tres")
const SKELETON := preload("res://data/enemies/cave/skeleton.tres")
const GUARDIAN := preload("res://data/enemies/cave/guardian.tres")
const PICKAXE := preload("res://data/items/starting/pickaxe.tres")
const BREAD := preload("res://data/items/starting/bread.tres")
const HEALTH_POTION := preload("res://data/items/starting/health_potion.tres")
const FLOOR_COLOR := Color(0.22, 0.22, 0.27)
const WALL_COLOR := Color(0.42, 0.4, 0.48)

## A torch hangs on the wall about every this many tiles.
const TORCH_STEP := 6
const TORCH_COLOR := Color(1.0, 0.62, 0.28)

## Where the player wakes up, and comes back after dying in here.
var entrance := Vector2.ZERO

## The tiles whose object was taken, opened, broken or defeated.
var used: Dictionary[Vector2i, bool] = {}

var _rows: PackedStringArray
var _things: Dictionary[Vector2i, Node2D] = {}
var _gate: Block


func build(player: Player) -> void:
	_rows = DungeonMap.MAP.strip_edges().split("\n")
	_round_corners()
	tile_set = FlatTiles.create()
	for y in _rows.size():
		for x in _rows[y].length():
			var cell := Vector2i(x, y)
			if _is_wall(cell):
				if _touches_floor(cell):
					set_cell(cell, 0, FlatTiles.SOLID)
			else:
				_spawn(_rows[y][x], map_to_local(cell), player)
	_hang_torches()


## On walls to the north, where one sees them.
func _hang_torches() -> void:
	for y in range(1, _rows.size()):
		var since := TORCH_STEP - 2
		for x in _rows[y].length():
			var cell := Vector2i(x, y)
			since += 1
			if since < TORCH_STEP or not _is_free(cell) or not _is_wall(cell + Vector2i.UP) or not _is_wall(cell + Vector2i(1, -1)) or not _is_wall(cell + Vector2i(-1, -1)):
				continue
			since = 0
			var torch := Models.stand("places/props", "torch")
			torch.position = Stage.place(map_to_local(cell) + Vector2(0, -8), 1.0)
			add_child(torch)
			var fire := Burst.create(BurstData.find(&"fire"), Color.WHITE, 0.6)
			fire.position = torch.position + Vector3(0.0, 0.34, 0.14)
			add_child(fire)
			var light := OmniLight3D.new()
			light.light_color = TORCH_COLOR
			light.light_energy = 1.6
			light.omni_range = 5.5
			light.position = torch.position + Vector3(0.0, 0.5, 0.5)
			add_child(light)


## Fills the corners of rooms with a few random steps, so they look dug out.
## A corner is only filled when the three tiles next to it stay open, so this
## can never close a way.
func _round_corners() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 5
	for i in 4:
		for y in range(1, _rows.size() - 1):
			for x in range(1, _rows[y].length() - 1):
				if _rows[y][x] != "." or random.randf() < 0.3:
					continue
				for side: Vector2i in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
					var cell := Vector2i(x, y)
					if _is_wall(cell - Vector2i(side.x, 0)) and _is_wall(cell - Vector2i(0, side.y)) \
							and _is_free(cell + Vector2i(side.x, 0)) and _is_free(cell + Vector2i(0, side.y)) \
							and _is_free(cell + side):
						var row := _rows[y]
						_rows[y] = row.left(x) + "#" + row.substr(x + 1)
						break


func _is_free(cell: Vector2i) -> bool:
	return not _is_wall(cell)


## 1 for every tile that is open, row by row.
func floor_mask() -> PackedByteArray:
	var mask := PackedByteArray()
	for y in _rows.size():
		for x in _rows[y].length():
			mask.append(0 if _is_wall(Vector2i(x, y)) else 1)
	return mask


## Brings back a saved cave: what was used up before is gone.
func restore(cells: Array) -> void:
	for cell: Vector2i in cells:
		used[cell] = true
		var thing: Node2D = _things.get(cell)
		if thing is Chest:
			thing.items = []
			thing.show_state(true)
		elif thing is Block and not thing.is_gate:
			rubble_broken.emit()
			thing.queue_free()
		elif thing != null:
			thing.queue_free()
			if thing is Enemy:
				_gate.queue_free()
		_things.erase(cell)


func _note(at: Vector2, node: Node2D, done: Signal) -> void:
	var cell := local_to_map(at)
	_things[cell] = node
	done.connect(func() -> void: used[cell] = true)


func _spawn(symbol: String, at: Vector2, player: Player) -> void:
	match symbol:
		"P":
			player.position = at
			entrance = at
		"K":
			_add_pickup(PICKAXE, at)
		"b":
			_add_pickup(BREAD, at)
		"h":
			_add_pickup(HEALTH_POTION, at)
		"s":
			_add_enemy(SLIME, 1, at, player)
		"k":
			_add_enemy(SKELETON, 2, at, player)
		"B":
			var guardian := _add_enemy(GUARDIAN, 3, at, player)
			_note(at, guardian, guardian.died)
			guardian.died.connect(func() -> void:
				_gate.open()
				gate_opened.emit())
		"R":
			var rubble := Block.new()
			rubble.broken.connect(rubble_broken.emit)
			_note(at, rubble, rubble.broken)
			_add(rubble, at)
		"G":
			_gate = Block.new()
			_gate.is_gate = true
			_add(_gate, at)
		"1", "2", "3":
			var chest := Chest.new()
			chest.items = ChestLoot.CHESTS[symbol].duplicate()
			_note(at, chest, chest.emptied)
			_add(chest, at)


func _add(node: Node2D, at: Vector2) -> void:
	node.position = at
	add_child(node)


func _add_pickup(item: ItemData, at: Vector2) -> void:
	var pickup := Pickup.new()
	pickup.item = item
	_note(at, pickup, pickup.taken)
	_add(pickup, at)


func _add_enemy(data: EnemyData, level: int, at: Vector2, player: Player) -> Enemy:
	var enemy := Enemy.create(data, level, at, player, Regions.all()[0])
	add_child(enemy)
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
