class_name Walking
extends Node
## Takes the player to where they right click, around whatever stands in the
## way. Holding the button keeps walking after the mouse. A tree, a shop or a
## person that was clicked is used on arrival, and an enemy is fought until it falls.

## In pixels. The body is a bit wider than this, so it slides past corners.
const WIDTH := 4.8
const ARRIVED := 2.0
const CORNER := 5.0
## Holding the mouse this close to the hero stands still.
const STANDS := 7.0
## It slows down over the last bit: this much speed for every pixel left.
const SLOWS := 30.0
const THINK_SECONDS := 0.2
const STUCK_SECONDS := 0.4
## How long it remembers which tiles are blocked. Trees can fall.
const REMEMBER_SECONDS := 2.0
## Tiles around the way in which it looks for a way around.
const LOOKS_AROUND := 9
const MARK_RADIUS := 10.0
const MARK_COLOR := Color(1.0, 0.86, 0.45)
const FOE_COLOR := Color(1.0, 0.3, 0.22)

## The enemy to fight, or what to use on arrival: a tree, a shop, a person. Or null.
var errand: Node2D

var _player: Player
var _way := PackedVector2Array()
var _held := false
var _think := 0.0
var _stuck := 0.0
var _tried_again := false
var _before := Vector2.ZERO
var _blocked: Dictionary[Vector2i, bool] = {}
var _forget := 0.0
var _body := CircleShape2D.new()


func _init(player: Player) -> void:
	_player = player
	_body.radius = WIDTH


func is_walking() -> bool:
	return not _way.is_empty()


func is_held() -> bool:
	return _held


func stop() -> void:
	pause()
	errand = null


## Stands still, but does not forget who it was after.
func pause() -> void:
	_way.clear()


## Called every step of the rules. Returns where to go now, in pixels per second.
func steer(delta: float, mouse: Vector2, over_button: bool) -> Vector2:
	_forget -= delta
	if _forget <= 0.0:
		_forget = REMEMBER_SECONDS
		_blocked.clear()
	_think -= delta
	var keys := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if keys != Vector2.ZERO:
		stop()
		return keys * _player.speed()

	if Input.is_action_just_pressed("walk") and not over_button:
		errand = _player.errand_at(mouse)
		_held = errand == null
		_go(mouse if _held else errand.global_position, true)
		if _is_foe(errand):
			_player.selection.select(errand)
			Effects.wave(errand.global_position, MARK_RADIUS + errand.radius, FOE_COLOR, 0.4)
		else:
			Effects.wave(mouse, MARK_RADIUS, MARK_COLOR, 0.4)
	elif not Input.is_action_pressed("walk"):
		_held = false
	elif _held:
		if mouse.distance_to(_player.global_position) < STANDS:
			_way.clear()
		else:
			_go(mouse, false)

	if errand != null:
		_look_after_errand()
	return _follow(delta)


func _look_after_errand() -> void:
	if not is_instance_valid(errand) or errand.is_queued_for_deletion() or (errand is Harvestable and errand.is_gathered):
		stop()
	elif _is_foe(errand):
		_fight()
	elif errand is Harvestable:
		if _player.gathering.is_in_reach(errand):
			var resource: Harvestable = errand
			stop()
			_player.gathering.begin(resource)
		elif not is_walking():
			_go(errand.global_position, false)
	elif _player.station == errand:
		stop()
		_player.station_used.emit(_player.station)
	elif not is_walking():
		_go(errand.global_position, false)


func _is_foe(thing: Node2D) -> bool:
	return thing is Enemy or thing is Block


func _fight() -> void:
	if (errand is Enemy and (errand.health <= 0 or errand.is_ally)) or _player.fighting_weapon() == null:
		stop()
	elif _player.is_dashing():
		pass
	elif _player.can_strike(errand):
		pause()
		_tried_again = false
		_player.strike(errand)
	else:
		_go(errand.global_position, false)


func _follow(delta: float) -> Vector2:
	var here := _player.global_position
	while _way.size() > 1 and here.distance_to(_way[0]) < CORNER:
		_way.remove_at(0)
	if _way.is_empty():
		_stuck = 0.0
		return Vector2.ZERO
	var step := _way[0] - here
	if _way.size() == 1 and step.length() < ARRIVED:
		stop()
		return Vector2.ZERO
	# Something that was not there before, or a corner that is too tight.
	_stuck = _stuck + delta if here.distance_to(_before) < _player.speed() * delta * 0.25 and not _player.is_dashing() else 0.0
	_before = here
	if _stuck > STUCK_SECONDS and not _held:
		_stuck = 0.0
		if _tried_again:
			stop()
			return Vector2.ZERO
		_tried_again = true
		_blocked.clear()
		_way = _find(here, _way[-1])
		return Vector2.ZERO
	var pace := _player.speed()
	if _way.size() == 1:
		pace = minf(pace, step.length() * SLOWS)
	return step.normalized() * pace


func _go(goal: Vector2, is_new: bool) -> void:
	if is_new:
		_tried_again = false
		_stuck = 0.0
	elif _think > 0.0:
		# While the mouse moves, the end of the way moves along.
		if _way.size() == 1:
			_way[0] = goal
		return
	_think = THINK_SECONDS
	var here := _player.global_position
	_way = PackedVector2Array([goal]) if _is_free(here, goal) else _find(here, goal)


func _is_free(from: Vector2, to: Vector2) -> bool:
	var query := _query(from)
	query.motion = to - from
	return _player.get_world_2d().direct_space_state.cast_motion(query)[0] >= 1.0


func _query(at: Vector2) -> PhysicsShapeQueryParameters2D:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = _body
	query.transform = Transform2D(0.0, at)
	query.collision_mask = Player.WORLD_MASK
	return query


## The shortest way over the tiles, or as close to the goal as it gets.
func _find(from: Vector2, goal: Vector2) -> PackedVector2Array:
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
	var space := _player.get_world_2d().direct_space_state
	var query := _query(from)
	for y in range(grid.region.position.y, grid.region.end.y):
		for x in range(grid.region.position.x, grid.region.end.x):
			var tile := Vector2i(x, y)
			if not _blocked.has(tile):
				query.transform.origin = (Vector2(tile) + Vector2(0.5, 0.5)) * FlatTiles.SIZE
				_blocked[tile] = not space.intersect_shape(query, 1).is_empty()
			if _blocked[tile] and tile != start:
				grid.set_point_solid(tile)
	# There may be room right there, even when the middle of the tile is taken.
	query.transform.origin = goal
	var has_room := space.intersect_shape(query, 1).is_empty()
	if has_room:
		grid.set_point_solid(end, false)
	var tiles := grid.get_point_path(start, end, true)
	if tiles.is_empty():
		return PackedVector2Array()
	if has_room and Vector2i((tiles[-1] / FlatTiles.SIZE).floor()) == end:
		tiles[-1] = goal
	elif not _blocked[end]:
		tiles.append(goal)
	# Leaves out every corner that can be cut.
	var way := PackedVector2Array()
	var last := from
	for i in range(1, tiles.size()):
		if i + 1 == tiles.size() or not _is_free(last, tiles[i + 1]):
			last = tiles[i]
			way.append(last)
	return way
