class_name PathWalker
extends RefCounted
## Leads one creature, soldier or companion around whatever stands in its way.
## The player has walking.gd, which does the same for clicks.

const THINK_SECONDS := 0.25
const CORNER := 5.0
## Slower than this, in pixels per second, it is stuck.
const CRAWLS := 4.0
const STUCK_SECONDS := 0.5
## How long it steps aside then, such as around others of its kind.
const ASIDE_SECONDS := 0.35
## After walking this long without trouble, it is not stuck any more.
const FREE_SECONDS := 1.0

var _body: CharacterBody2D
var _width := 5.0
var _way := PackedVector2Array()
var _is_straight := false
var _think := 0.0
var _stuck := 0.0
var _aside := 0.0
var _side := 1.0
var _before := Vector2.INF
## How often it got stuck lately.
var _times_stuck := 0
var _free := 0.0


## Width is half the body, in pixels.
func _init(body: CharacterBody2D, width: float) -> void:
	_body = body
	_width = maxf(width - 0.2, 1.0)


func stop() -> void:
	_way.clear()
	_think = 0.0
	_stuck = 0.0
	_aside = 0.0
	_times_stuck = 0
	_before = Vector2.INF


## If it has tried this often to get past something.
func is_stuck(times := 2) -> bool:
	return _times_stuck >= times


func can_walk_straight(to: Vector2) -> bool:
	return WayFinder.is_free(_body.get_world_2d().direct_space_state, _body.global_position, to, _width)


## Call it in every step while it walks. Returns the direction to go now. The
## goal can move. `near` is how close, in pixels, is close enough.
func toward(goal: Vector2, delta: float, near := 0.0) -> Vector2:
	var here := _body.global_position
	_look_if_stuck(here, delta)
	_think -= delta
	if _think <= 0.0:
		_find_way(here, goal, near)
	elif _is_straight:
		_way[0] = goal
	while _way.size() > 1 and here.distance_to(_way[0]) < CORNER:
		_way.remove_at(0)
	# At the end of the way it walks straight on, as far as there is room.
	var next := _way[0] if not _way.is_empty() and here.distance_to(_way[0]) > 2.0 else goal
	var direction := here.direction_to(next)
	if _aside > 0.0:
		_aside -= delta
		return direction.rotated(_side * PI * 0.4)
	return direction


func _find_way(here: Vector2, goal: Vector2, near: float) -> void:
	_is_straight = can_walk_straight(goal.move_toward(here, near))
	if _is_straight:
		_way = PackedVector2Array([goal])
	elif WayFinder.may_search():
		_way = WayFinder.find(_body.get_world_2d().direct_space_state, here, goal, _width)
	else:
		return
	# Not all of them think in the same step.
	_think = THINK_SECONDS * randf_range(0.8, 1.3)


func _look_if_stuck(here: Vector2, delta: float) -> void:
	if here.distance_to(_before) < CRAWLS * delta:
		_stuck += delta
		_free = 0.0
	else:
		_stuck = 0.0
		_free += delta
		if _free > FREE_SECONDS:
			_times_stuck = 0
	_before = here
	if _stuck > STUCK_SECONDS:
		_stuck = 0.0
		_times_stuck += 1
		_aside = ASIDE_SECONDS
		_side = 1.0 if randf() < 0.5 else -1.0
		_think = 0.0
