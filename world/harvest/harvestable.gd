class_name Harvestable
extends StaticBody2D
## A tree or rock. The player clicks it to gather, see player/gathering.gd.
## It disappears when gathered and comes back later, while nobody is looking.

const RETRY_SECONDS := 3.0

var data: HarvestData
var radius := 10.0
var is_gathered := false

var _shape: CollisionShape2D
var _highlighted := false
var _shake := 0.0


func _ready() -> void:
	collision_layer = Player.WORLD_MASK
	collision_mask = 0
	_shape = CollisionShape2D.new()
	if data.shape == HarvestData.Shape.CIRCLE:
		_shape.shape = CircleShape2D.new()
		_shape.shape.radius = radius
	else:
		_shape.shape = RectangleShape2D.new()
		_shape.shape.size = Vector2(radius, radius) * 2.0
	add_child(_shape)


## Removes it from the world and returns how much material it gave.
func gather() -> int:
	_set_gathered(true)
	_return_after(data.return_seconds)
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
	draw_set_transform(Vector2(_shake, 0.0))
	if data.shape == HarvestData.Shape.CIRCLE:
		draw_circle(Vector2.ZERO, radius, data.color)
		if _highlighted:
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color.WHITE, 1.0)
	else:
		var box := Rect2(-radius, -radius, radius * 2.0, radius * 2.0)
		draw_rect(box, data.color)
		if _highlighted:
			draw_rect(box, Color.WHITE, false, 1.0)
