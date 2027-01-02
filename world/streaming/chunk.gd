class_name Chunk
extends Node2D
## One loaded square of the world, built from a ChunkPlan.

const RESPAWN_SECONDS := 25.0
const BOSS_RESPAWN_SECONDS := 300.0
const CHEST_SECONDS := 600.0
const RETRY_SECONDS := 3.0
const BATCH := 8
## Keys in the ledger: resources count from 0, mobs and chests from these.
const MOB_KEYS := 1000
const CHEST_KEYS := 2000
const SOLDIER_KEYS := 3000
const SOLDIER_SECONDS := 150.0
const SQUAD_SIZE := 3

var plan: ChunkPlan

var _player: Player
var _ledger: Ledger
var _war: War


## Far away chunks are spread over a few frames, so walking stays smooth.
func build(from: ChunkPlan, tiles: TileSet, player: Player, ledger: Ledger, war: War, at_once: bool) -> void:
	plan = from
	y_sort_enabled = true
	_war = war
	_player = player
	_ledger = ledger
	_build_ground(tiles)
	_build_details()
	for i in plan.resources.size():
		if not at_once and i % BATCH == 0:
			await get_tree().process_frame
		_build_resource(i)
	if not at_once:
		await get_tree().process_frame
	for i in plan.mobs.size():
		_spawn_mob_later(i, _ledger.seconds_left(_key(MOB_KEYS + i)))
	for i in plan.chests.size():
		_build_chest(i)
	for i in plan.squads.size():
		_send_squad(i)


func _key(number: int) -> Vector3i:
	return Vector3i(plan.chunk.x, plan.chunk.y, number)


func _build_ground(tiles: TileSet) -> void:
	add_child(GroundPicture.new(plan))
	var layer := TileMapLayer.new()
	layer.tile_set = tiles
	layer.position = Vector2(plan.origin() * FlatTiles.SIZE)
	for y in ChunkPlan.SIZE:
		for x in ChunkPlan.SIZE:
			var at := (y + ChunkPlan.PAD) * ChunkPlan.WIDTH + x + ChunkPlan.PAD
			if plan.ground[at] >= Ground.ROCK_EDGE:
				layer.set_cell(Vector2i(x, y), 0, FlatTiles.SOLID)
	add_child(layer)


## Tufts of grass and small flowers.
func _build_details() -> void:
	var details := Node2D.new()
	details.z_index = -9
	details.draw.connect(func() -> void:
		var tuft := VectorArt.picture("nature/tuft")
		var flower := VectorArt.picture("nature/flower")
		for row: Array in plan.details:
			var is_flower: bool = row[1] == 2.0
			var wide: float = 5.0 if is_flower else row[1] * 2.1
			details.draw_texture_rect(flower if is_flower else tuft, Rect2(row[0], Vector2(wide, wide)), false, row[2]))
	add_child(details)


func _build_resource(i: int) -> void:
	var row: Array = plan.resources[i]
	var resource := Harvestable.new()
	resource.data = row[0]
	resource.position = row[1]
	resource.radius = row[2]
	resource.gone_for = _ledger.seconds_left(_key(i))
	resource.was_gathered.connect(func() -> void: _ledger.mark(_key(i), resource.data.return_seconds))
	add_child(resource)


func _spawn_mob_later(i: int, seconds: float) -> void:
	if seconds <= 0.0:
		_spawn_mob(i)
	else:
		get_tree().create_timer(seconds, false).timeout.connect(_try_to_spawn_mob.bind(i))


func _try_to_spawn_mob(i: int) -> void:
	if View.shows(self, plan.mobs[i][2]):
		_spawn_mob_later(i, RETRY_SECONDS)
	else:
		_spawn_mob(i)


func _spawn_mob(i: int) -> void:
	var row: Array = plan.mobs[i]
	var enemy := Enemy.create(row[0], row[1], row[2], _player, row[4])
	enemy.is_elite = row[3]
	enemy.died.connect(func() -> void:
		var seconds := BOSS_RESPAWN_SECONDS if enemy.data.is_boss else RESPAWN_SECONDS
		_ledger.mark(_key(MOB_KEYS + i), seconds)
		_spawn_mob_later(i, seconds))
	add_child(enemy)


## Soldiers of whoever holds the region now, or of both sides at once.
func _send_squad(i: int) -> void:
	var row: Array = plan.squads[i]
	var sides: Array[StringName] = [_war.holder_of(row[2])]
	if row[3] or sides[0] == &"":
		sides = [&"light", &"dark"]
	for number in sides.size() * SQUAD_SIZE:
		@warning_ignore("integer_division")
		var side := number / SQUAD_SIZE
		var key := _key(SOLDIER_KEYS + i * 10 + number)
		if _ledger.seconds_left(key) > 0.0:
			continue
		var at: Vector2 = row[0] + Vector2.from_angle(number * TAU / SQUAD_SIZE) * 13.0 + Vector2(side * 80.0 - (sides.size() - 1) * 40.0, 0)
		var soldier := _war.recruit(sides[side], number + chunk_number(), row[1], at, row[2])
		soldier.died.connect(func() -> void: _ledger.mark(key, SOLDIER_SECONDS))
		add_child(soldier)


func chunk_number() -> int:
	return absi(plan.chunk.x * 3 + plan.chunk.y)


func _build_chest(i: int) -> void:
	var chest := Chest.new()
	chest.position = plan.chests[i][0]
	if _ledger.seconds_left(_key(CHEST_KEYS + i)) <= 0.0:
		chest.items = ChestLoot.for_tier(plan.chests[i][1])
	chest.emptied.connect(func() -> void: _ledger.mark(_key(CHEST_KEYS + i), CHEST_SECONDS))
	add_child(chest)
