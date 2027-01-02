class_name Block
extends StaticBody2D
## A solid tile that can go away: rubble you dig through, or the exit gate.

signal broken

const SIZE := 16.0
const GATE_SCALE := 0.5
const RUBBLE_SCALE := 1.05

var is_gate := false
var hits_left := 3.0
var radius := 8.0

var _model: MeshInstance3D


func _ready() -> void:
	collision_layer = Player.WORLD_MASK
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(SIZE, SIZE)
	shape.shape = box
	add_child(shape)
	_build_model()
	if not is_gate:
		add_to_group("hittable")


func take_hit(_damage: int, _direction: Vector2, weapon: ItemData) -> void:
	if weapon == null or weapon.tool != ItemData.Tool.PICKAXE:
		FloatingText.spawn(self, "clink", Color(0.8, 0.8, 0.8))
		return
	hits_left -= weapon.tool_power
	Effects.burst(&"chips_stone", global_position, 0.5, Color(0.62, 0.52, 0.42))
	_model.scale = Vector3.ONE * RUBBLE_SCALE * lerpf(0.55, 1.0, clampf(hits_left / 3.0, 0.0, 1.0))
	if hits_left <= 0:
		open()


func open() -> void:
	broken.emit()
	_leave()
	queue_free()


func _build_model() -> void:
	_model = Models.stand("places/gate" if is_gate else "places/rubble", "", Color(0.5, 0.49, 0.58) if is_gate else Color(0.62, 0.52, 0.42), Color(0.5, 0.85, 1.0))
	if is_gate:
		# It closes a way that leads east.
		_model.rotation.y = PI / 2.0
		_model.scale = Vector3(GATE_SCALE, GATE_SCALE * 1.1, GATE_SCALE)
	else:
		_model.scale = Vector3.ONE * RUBBLE_SCALE
	Stage.stand_at(self, _model)


## The gate sinks into the ground, and rubble falls apart.
func _leave() -> void:
	if Stage.current == null:
		return
	_model.reparent(Stage.current)
	var tween := _model.create_tween()
	if is_gate:
		Effects.shake(global_position, 0.5)
		Effects.burst(&"dust", global_position, 0.1, Color(0.6, 0.58, 0.66), 1.6)
		tween.tween_property(_model, "position:y", -3.6, 1.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	else:
		Effects.burst(&"rocks", global_position, 0.3, Color(0.62, 0.52, 0.42), 0.7)
		Effects.burst(&"dust", global_position, 0.1, Color(0.6, 0.54, 0.46))
		tween.tween_property(_model, "scale", Vector3.ONE * 0.05, 0.18)
	tween.tween_callback(_model.queue_free)