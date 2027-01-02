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


func _init(player: Player) -> void:
	_player = player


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
	_stuck = _stuck + delta if here.distance_to(_before) < _player.speed() * delta * 0.25 and not _player.is_dashing() and not _player.is_striking() else 0.0
	_before = here
	if _stuck > STUCK_SECONDS and not _held:
		_stuck = 0.0
		if _tried_again:
			stop()
			return Vector2.ZERO
		_tried_again = true
		WayFinder.forget()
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
	return WayFinder.is_free(_player.get_world_2d().direct_space_state, from, to, WIDTH)


func _find(from: Vector2, goal: Vector2) -> PackedVector2Array:
	return WayFinder.find(_player.get_world_2d().direct_space_state, from, goal, WIDTH)
