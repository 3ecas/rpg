class_name Harvestable
extends StaticBody2D
## Something to gather from. The player clicks it, see player/gathering.gd.
## It disappears when gathered and comes back later, while nobody is looking.

signal was_gathered

const RETRY_SECONDS := 3.0
## The size that the models are made for, in pixels.
const TREE_SIZE := 11.0
const STONE_SIZE := 9.0
const PLANT_SIZE := 4.0
## Trees can be clicked anywhere up to here, in meters.
const TREE_HEIGHT := 2.4
const FALL_SECONDS := 0.9
## Small plants can be clicked but do not block the way.
const PLANT_MASK := 16

var data: HarvestData
var radius := 10.0
var is_gathered := false
## Set when it was gathered before this part of the world was loaded.
var gone_for := 0.0

var _shape: CollisionShape2D
var _model: MeshInstance3D
var _ring: GroundMark
var _size := 1.0
var _turn := 0.0


func _ready() -> void:
	collision_layer = PLANT_MASK if data.tool == ItemData.Tool.NONE else Player.WORLD_MASK
	collision_mask = 0
	_shape = CollisionShape2D.new()
	_shape.shape = CircleShape2D.new()
	_shape.shape.radius = maxf(radius, 6.0) if data.tool == ItemData.Tool.NONE else radius
	add_child(_shape)
	_build_model()
	if gone_for > 0.0:
		_set_gathered(true)
		_return_after(gone_for)


## Removes it from the world and returns how much material it gave.
func gather() -> int:
	_set_gathered(true)
	_fall()
	_return_after(data.return_seconds)
	was_gathered.emit()
	return randi_range(data.drop_min, data.drop_max)


func is_tree() -> bool:
	return data.trunk.a > 0.0


func set_highlighted(on: bool) -> void:
	_model.set_instance_shader_parameter(&"flash", Color(1.0, 0.95, 0.7, 0.16) if on else Color.TRANSPARENT)
	if on and _ring == null:
		_ring = GroundMark.create(GroundMark.Kind.FEET, maxf(radius * 1.7, 9.0) / Stage.UNIT, Color(1.0, 0.92, 0.6))
		_ring.position = Stage.place(global_position, GroundMark.HEIGHT)
		add_child(_ring)
	elif _ring != null:
		_ring.visible = on


## It bends away from whoever works on it. 1 is the moment of the blow.
func shake(amount: float, from := Vector2.LEFT) -> void:
	var lean := (global_position - from).normalized() * amount * (0.07 if is_tree() else 0.05)
	_model.rotation = Vector3(lean.y, _turn, -lean.x)


## What flies off it with every blow.
func chip(from: Vector2) -> void:
	var at := global_position + global_position.direction_to(from) * radius * 0.6
	if data.tool == ItemData.Tool.NONE:
		Effects.burst(&"leaves", at, 0.3, data.color, 0.5)
	elif is_tree():
		Effects.burst(&"chips_wood", at, 0.55, data.trunk.lightened(0.2))
		Effects.burst(&"leaves", global_position, 1.9, data.color, 0.5)
	else:
		Effects.burst(&"chips_stone", at, 0.45, data.color)
		Effects.burst(&"spark", at, 0.45, Color(1.0, 0.85, 0.5), 0.5)


func _build_model() -> void:
	var path := "nature/%s" % data.look
	var pieces := Models.pieces(path)
	var number := absi(hash(Vector2i(position)))
	_model = Models.stand(path, pieces[number % pieces.size()], data.color, data.trunk if is_tree() else data.color.lerp(Color.WHITE, 0.3))
	_turn = number % 360 * TAU / 360.0
	_size = radius / (TREE_SIZE if is_tree() else PLANT_SIZE if data.tool == ItemData.Tool.NONE else STONE_SIZE)
	_model.set_instance_shader_parameter(&"hides", 1.0 if is_tree() else 0.0)
	_model.rotation.y = _turn
	_model.scale = Vector3.ONE * _size
	_model.position = Stage.place(global_position)
	add_child(_model)


## The last blow: trees topple over, stones burst, plants are gone.
func _fall() -> void:
	_model.visible = true
	set_highlighted(false)
	var tween := create_tween()
	if is_tree():
		var side := Vector3(0.0, 0.0, -1.0 if get_instance_id() % 2 == 0 else 1.0)
		var upright := _model.quaternion
		tween.tween_method(func(angle: float) -> void: _model.quaternion = Quaternion(side, angle) * upright, 0.0, PI * 0.47, FALL_SECONDS) \
				.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_callback(func() -> void:
			Effects.burst(&"dust", global_position, 0.1, Color(0.7, 0.64, 0.52), 1.6)
			Effects.burst(&"leaves", global_position + Vector2(-side.z * 30.0, 0.0), 0.5, data.color, 2.0)
			Effects.shake(global_position, 0.25))
		tween.tween_interval(0.3)
	else:
		chip(global_position + Vector2(0, 20))
		Effects.burst(&"dust", global_position, 0.1, data.color.lightened(0.2))
	tween.tween_method(func(value: float) -> void: _model.set_instance_shader_parameter(&"gone", value), 0.0, 1.0, 0.45)
	tween.tween_callback(func() -> void: _model.visible = not is_gathered)


func _show_again() -> void:
	_model.set_instance_shader_parameter(&"gone", 0.0)
	_model.rotation = Vector3(0.0, _turn, 0.0)
	_model.visible = true


func _return_after(seconds: float) -> void:
	get_tree().create_timer(seconds, false).timeout.connect(_try_to_return)


func _try_to_return() -> void:
	if View.shows(global_position):
		_return_after(RETRY_SECONDS)
	else:
		_set_gathered(false)


func _set_gathered(gathered: bool) -> void:
	is_gathered = gathered
	visible = not gathered
	_model.visible = not gathered
	if not gathered:
		_show_again()
	_shape.set_deferred("disabled", gathered)
