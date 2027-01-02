class_name Harvestable
extends StaticBody2D
## Something to gather from. The player clicks it, see player/gathering.gd.
## It disappears when gathered and comes back later, while nobody is looking.

signal was_gathered

const RETRY_SECONDS := 3.0
## Small plants can be clicked but do not block the way.
const PLANT_MASK := 16

var data: HarvestData
var radius := 10.0
var is_gathered := false
## Set when it was gathered before this part of the world was loaded.
var gone_for := 0.0

var _shape: CollisionShape2D
var _highlighted := false
var _shake := 0.0


func _ready() -> void:
	collision_layer = PLANT_MASK if data.tool == ItemData.Tool.NONE else Player.WORLD_MASK
	collision_mask = 0
	_shape = CollisionShape2D.new()
	_shape.shape = CircleShape2D.new()
	_shape.shape.radius = maxf(radius, 6.0) if data.tool == ItemData.Tool.NONE else radius
	add_child(_shape)
	if gone_for > 0.0:
		_set_gathered(true)
		_return_after(gone_for)


## Removes it from the world and returns how much material it gave.
func gather() -> int:
	_set_gathered(true)
	_return_after(data.return_seconds)
	was_gathered.emit()
	return randi_range(data.drop_min, data.drop_max)


func set_highlighted(on: bool) -> void:
	_highlighted = on
	queue_redraw()


func shake(amount: float) -> void:
	_shake = amount
	queue_redraw()


func _return_after(seconds: float) -> void:
	get_tree().create_timer(seconds, false).timeout.connect(_try_to_return)


func _try_to_return() -> void:
	if View.shows(self, global_position):
		_return_after(RETRY_SECONDS)
	else:
		_set_gathered(false)


func _set_gathered(gathered: bool) -> void:
	is_gathered = gathered
	visible = not gathered
	_shape.set_deferred("disabled", gathered)


func _draw() -> void:
	var is_tree := data.trunk.a > 0.0
	var half := radius * (1.55 if is_tree else 1.4)
	var foot := radius * (0.85 if is_tree else 1.05)
	VectorArt.draw_shadow(self, Vector2(0, foot - radius * 0.15), half * (1.35 if is_tree else 1.9))
	if _highlighted:
		draw_set_transform(Vector2(0, foot - radius * 0.15), 0.0, Vector2(1.0, 0.42))
		draw_arc(Vector2.ZERO, half * 0.95, 0.0, TAU, 32, Color(1.0, 0.95, 0.7), 1.6)
	# It bends from the foot when somebody works on it.
	draw_set_transform(Vector2(0, foot), _shake * 0.035)
	draw_texture_rect(VectorArt.picture("nature/%s" % data.look, data.color, data.trunk), Rect2(-half, -half * 2.0, half * 2.0, half * 2.0), false,
			Color(1.25, 1.25, 1.2) if _highlighted else Color.WHITE)
