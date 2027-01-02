class_name Figure
extends Node3D
## The body of somebody in the world. It follows a thing on the plane, turns
## where that goes, and stays behind for a moment when it is defeated.

## How fast it catches up with where the rules say it is, and turns.
const FOLLOWS := 24.0
const TURNS := 22.0
## Further than this in pixels it does not glide but is simply there.
const JUMP := 48.0
const FADE_SECONDS := 0.7

## Meters from the ground to the top of the head.
var tall := 1.5
var animation: AnimationPlayer
## How quickly it turns to where it looks.
var turns := TURNS

var _walker: Node2D
var _model: Node3D
var _parts: Array[MeshInstance3D] = []
var _at := Vector2.ZERO
var _yaw := 0.0
## How fast it is turning, in radians per second.
var _spin := 0.0
var _last_flash := Color.TRANSPARENT
var _is_gone := false


func _take(model: Node3D) -> void:
	_model = model
	add_child(model)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		_parts.append(part)
	animation = model.find_children("*", "AnimationPlayer", true, false)[0]


func follow(walker: Node2D) -> void:
	_walker = walker
	walker.add_child(self)
	_at = walker.global_position
	position = Stage.place(_at)
	_model.rotation.y = _yaw


## Called every frame by what it belongs to.
func move_along(delta: float) -> void:
	var goal := _walker.global_position
	_at = goal if _at.distance_to(goal) > JUMP else _at.lerp(goal, 1.0 - exp(-FOLLOWS * delta))
	position = Stage.place(_at)
	# A spring without any bounce: it starts to turn gently and ends gently.
	var off := angle_difference(_yaw, _model.rotation.y)
	var part := (_spin + turns * off) * delta
	var calm := exp(-turns * delta)
	_spin = (_spin - turns * part) * calm
	_model.rotation.y = _yaw + (off + part) * calm


func at() -> Vector2:
	return _at


func face(direction: Vector2, at_once := false) -> void:
	if direction.length_squared() < 0.001:
		return
	_yaw = Stage.turn_to(direction)
	if at_once:
		_spin = 0.0
		_model.rotation.y = _yaw


func tint(part: StringName, color: Color) -> void:
	for mesh in _parts:
		Models.tint(mesh, part, color)


## A color over everything. Clear takes it away.
func flash(color: Color) -> void:
	if color == _last_flash:
		return
	_last_flash = color
	for mesh in _parts:
		mesh.set_instance_shader_parameter(&"flash", color)


func play(clip: StringName, blend := 0.14, pace := 1.0) -> void:
	if animation.has_animation(clip):
		animation.play(clip, blend, pace)


## It falls, and crumbles away. What it belonged to can be freed.
func die() -> void:
	if _is_gone or Stage.current == null:
		return
	_is_gone = true
	flash(Color.TRANSPARENT)
	reparent(Stage.current)
	animation.active = true
	play(&"death", 0.08)
	var tween := create_tween()
	tween.tween_interval(animation.get_animation(&"death").length * 0.85)
	tween.tween_callback(func() -> void: Effects.burst(&"poof", _at, 0.3, Color(0.8, 0.78, 0.85), tall))
	_dissolve(tween)


## It turns to light and is gone at once, for one that was caught.
func vanish(color: Color) -> void:
	if _is_gone or Stage.current == null:
		return
	_is_gone = true
	reparent(Stage.current)
	flash(Color(color, 0.8))
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3.ONE * 0.05, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tween.tween_callback(queue_free)


func _dissolve(tween: Tween) -> void:
	tween.tween_method(func(value: float) -> void:
		for mesh in _parts:
			mesh.set_instance_shader_parameter(&"gone", value), 0.0, 1.0, FADE_SECONDS)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	if _is_gone or not is_instance_valid(_walker):
		return
	visible = View.shows(_walker.global_position) and _walker.visible
	animation.active = visible
	if visible:
		move_along(delta)
		_act(delta)


## What it does besides following. For the kinds of figures.
func _act(_delta: float) -> void:
	pass
