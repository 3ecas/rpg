class_name Wandering
extends RefCounted
## What a creature does while nothing happens: it walks a few steps, looks
## around, and walks on. It stays in the place where it lives.

const PAUSE := Vector2(1.5, 6.0)
## How far it goes at once, in pixels.
const STEP := Vector2(18.0, 75.0)
const TRIES := 4
## Compared to how fast it can run.
const PACE := 0.45
const ARRIVED := 5.0

## The middle of where it lives, and how far that reaches, in pixels.
var home := Vector2.ZERO
var reach := 28.0

var _body: CharacterBody2D
var _walker: PathWalker
var _goal := Vector2.INF
var _pause := randf_range(0.0, PAUSE.y)


func _init(body: CharacterBody2D, walker: PathWalker) -> void:
	_body = body
	_walker = walker


func is_home() -> bool:
	return _body.global_position.distance_to(home) < reach


## Something else came up.
func stop() -> void:
	if _goal != Vector2.INF:
		_goal = Vector2.INF
		_walker.stop()


## Call it in every step. Returns the direction to walk, or nothing.
func stroll(delta: float) -> Vector2:
	if _goal == Vector2.INF:
		_pause -= delta
		if _pause <= 0.0:
			_pause = randf_range(PAUSE.x, PAUSE.y)
			_goal = _pick()
		return Vector2.ZERO
	if _body.global_position.distance_to(_goal) < ARRIVED or _walker.is_stuck():
		stop()
		return Vector2.ZERO
	return _walker.toward(_goal, delta)


## A place it can see from here. From outside, back to where it lives.
func _pick() -> Vector2:
	var here := _body.global_position
	if not is_home():
		return home + Vector2.from_angle(randf() * TAU) * reach * 0.5 * randf()
	for i in TRIES:
		var spot := here + Vector2.from_angle(randf() * TAU) * randf_range(STEP.x, STEP.y)
		if spot.distance_to(home) < reach and _walker.can_walk_straight(spot):
			return spot
	return Vector2.INF
