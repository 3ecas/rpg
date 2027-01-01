class_name Harvestable
extends StaticBody2D
## A tree or rock. Hit it with the right tool until it gives its material.
## It leaves a stump behind and grows back later.

const HINT_PAUSE_MS := 2500

static var _last_hint := -HINT_PAUSE_MS

var data: HarvestData
var player: Player
var radius := 10.0
var hits_left := 1

var _shape: CollisionShape2D
var _flash := 0.0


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
	set_process(false)
	_grow()


func _process(delta: float) -> void:
	_flash -= delta
	if _flash <= 0.0:
		set_process(false)
		queue_redraw()


func take_hit(_damage: int, _direction: Vector2, weapon: ItemData) -> void:
	if weapon == null or hits_left <= 0:
		return
	if weapon.tool != data.tool:
		_show_hint()
		return
	hits_left -= weapon.tool_power
	_flash = 0.08
	set_process(true)
	queue_redraw()
	if hits_left <= 0:
		_give()
		_fall()


## Fighting next to trees would repeat this all the time, so it has a pause.
func _show_hint() -> void:
	if Time.get_ticks_msec() - _last_hint < HINT_PAUSE_MS:
		return
	_last_hint = Time.get_ticks_msec()
	FloatingText.spawn(self, data.hint, Color(0.85, 0.85, 0.85))


func _give() -> void:
	var count := randi_range(data.drop_min, data.drop_max)
	FloatingText.spawn(self, "+%d %s" % [count, data.drop.display_name], data.drop.color.lightened(0.3))
	var left := player.state.add_item(data.drop, count)
	if left > 0:
		player.said.emit("Your inventory is full.")
		Pickup.drop(get_parent(), data.drop, left, position)


func _fall() -> void:
	remove_from_group("hittable")
	_shape.set_deferred("disabled", true)
	get_tree().create_timer(data.regrow_seconds, false).timeout.connect(_try_to_grow)


func _try_to_grow() -> void:
	if player.global_position.distance_to(global_position) < radius + 14.0:
		get_tree().create_timer(3.0, false).timeout.connect(_try_to_grow)
	else:
		_grow()


func _grow() -> void:
	hits_left = data.hits
	add_to_group("hittable")
	_shape.set_deferred("disabled", false)
	queue_redraw()


func _draw() -> void:
	if hits_left <= 0:
		draw_circle(Vector2.ZERO, 3.0, data.color.darkened(0.4))
		return
	var color := Color.WHITE if _flash > 0.0 else data.color
	var r := radius * lerpf(0.7, 1.0, float(hits_left) / data.hits)
	if data.shape == HarvestData.Shape.CIRCLE:
		draw_circle(Vector2.ZERO, r, color)
	else:
		draw_rect(Rect2(-r, -r, r * 2.0, r * 2.0), color)
