class_name Dungeon
extends TileMapLayer
## Builds the level from the text map below. Edit the map to change the dungeon.
##
##   #  wall          .  floor         P  player start
##   K  pickaxe       R  rubble        b  bread          h  health potion
##   s  slime         k  skeleton      B  guardian
##   1 2 3  chests    G  exit gate     X  exit

signal exit_reached
signal rubble_broken
signal gate_opened

const TILE := 16
const MAP := """
####################################################
#.........######............########################
#..P......######..........b.########################
#.........######...s........########################
#.......K....R..............########################
#.........######........s...############.......#####
#.........######............############...X...#####
#.........######..s.........############.......#####
################..........1.############.......#####
################............############.......#####
#####################.#####################.########
#####################.#####################.########
#####################.#####################G########
#####################.###############..............#
#####################.###############..............#
#.........#####................######..............#
#.........#####..k.............######..............#
#...2.....#####................######......B.......#
#.........#####..............3.######..............#
#...........R......................................#
#.......s.#####...........k....######..............#
#.........#####................######..............#
#.h.......#####.....s..........######..............#
#.........#####................######..............#
#####################################..............#
####################################################
"""

const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const PICKAXE := preload("res://data/items/pickaxe.tres")
const BREAD := preload("res://data/items/bread.tres")
const HEALTH_POTION := preload("res://data/items/health_potion.tres")

## Items are [item, count] pairs.
const CHESTS := {
	"1": {"items": [
		[preload("res://data/items/cap.tres"), 1],
		[preload("res://data/items/health_potion.tres"), 2],
	]},
	"2": {"items": [
		[preload("res://data/items/sword.tres"), 1],
		[preload("res://data/items/shield.tres"), 1],
		[preload("res://data/items/trousers.tres"), 1],
	], "ability": preload("res://data/abilities/firebolt.tres")},
	"3": {"items": [
		[preload("res://data/items/vest.tres"), 1],
		[preload("res://data/items/boots.tres"), 1],
		[preload("res://data/items/swift_potion.tres"), 1],
	]},
}

const FLOOR_A := Vector2i(0, 0)
const FLOOR_B := Vector2i(1, 0)
const WALL_TOP := Vector2i(2, 0)
const WALL_FACE := Vector2i(3, 0)

var _rows: PackedStringArray
var _gate: Block


func build(player: Player) -> void:
	_rows = MAP.strip_edges().split("\n")
	tile_set = _make_tile_set()
	for y in _rows.size():
		for x in _rows[y].length():
			var cell := Vector2i(x, y)
			if _is_wall(cell):
				if _touches_floor(cell):
					var face := not _is_wall(cell + Vector2i.DOWN)
					set_cell(cell, 0, WALL_FACE if face else WALL_TOP)
			else:
				set_cell(cell, 0, FLOOR_B if (x * 7 + y * 13) % 5 == 0 else FLOOR_A)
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
			chest.items = CHESTS[symbol].items.duplicate()
			chest.ability = CHESTS[symbol].get("ability")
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


## Placeholder tiles, painted in code. Swap in a real TileSet here later.
func _make_tile_set() -> TileSet:
	var image := Image.create(TILE * 4, TILE, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var colors := [Color(0.24, 0.23, 0.28), Color(0.27, 0.26, 0.31),
			Color(0.13, 0.12, 0.17), Color(0.4, 0.37, 0.43)]
	for tile in 4:
		image.fill_rect(Rect2i(tile * TILE, 0, TILE, TILE), colors[tile])
		for i in 10:
			var pixel := Vector2i(tile * TILE + random.randi_range(1, 14), random.randi_range(1, 14))
			image.set_pixelv(pixel, colors[tile].darkened(0.18))
	# Brick lines on the wall face, a tile edge on the floors.
	var mortar: Color = colors[3].darkened(0.35)
	for y in [5, 10, 15]:
		image.fill_rect(Rect2i(3 * TILE, y, TILE, 1), mortar)
	for brick in [Vector2i(5, 0), Vector2i(12, 5), Vector2i(4, 10)]:
		image.fill_rect(Rect2i(3 * TILE + brick.x, brick.y, 1, 5), mortar)
	for tile in 2:
		image.fill_rect(Rect2i(tile * TILE, 15, TILE, 1), colors[tile].darkened(0.12))
		image.fill_rect(Rect2i(tile * TILE + 15, 0, 1, TILE), colors[tile].darkened(0.12))

	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(TILE, TILE)
	tiles.add_physics_layer()
	tiles.set_physics_layer_collision_layer(0, Player.WORLD_MASK)
	tiles.set_physics_layer_collision_mask(0, 0)
	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = Vector2i(TILE, TILE)
	tiles.add_source(source, 0)
	for x in 4:
		source.create_tile(Vector2i(x, 0))
	var half := TILE / 2.0
	var square := PackedVector2Array([Vector2(-half, -half), Vector2(half, -half),
			Vector2(half, half), Vector2(-half, half)])
	for wall in [WALL_TOP, WALL_FACE]:
		var data := source.get_tile_data(wall, 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, square)
	return tiles
