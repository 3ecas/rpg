class_name Gathering
extends Node2D
## Gathers from a tree or rock that was clicked. The player stands still while
## the bar fills, then the material goes straight into the inventory.

## How close to the edge of a resource the player has to stand.
const REACH := 18.0
## With an enemy chasing the player this close, a click always attacks.
const ENEMY_DISTANCE := 60.0
const CHOP_SECONDS := 0.5
const HINT_PAUSE_MS := 1000
const BAR := Rect2(-14, -17, 28, 4)

var target: Harvestable
## The axe or pickaxe in use. Plants need none.
var tool: ItemData

var _player: Player
var _elapsed := 0.0
var _needed := 1.0
var _hovered: Harvestable
var _last_hint := -HINT_PAUSE_MS


func _init(player: Player) -> void:
	_player = player
	z_index = 10


func is_active() -> bool:
	return target != null


## Outlines the resource under the mouse when it is close enough to gather.
func hover(point: Vector2) -> void:
	var found := _resource_at(point)
	if found != null and not _in_reach(found):
		found = null
	if found != _hovered:
		if _hovered != null:
			_hovered.set_highlighted(false)
		_hovered = found
		if _hovered != null:
			_hovered.set_highlighted(true)


## Returns true if the click was meant for a resource, so it is not an attack.
func click(point: Vector2) -> bool:
	var found := _resource_at(point)
	if found == null or _enemy_is_close():
		return false
	if not _in_reach(found):
		_hint("Move closer")
		return false
	var best := _player.state.best_tool(found.data.tool)
	if best == null and found.data.tool != ItemData.Tool.NONE:
		_hint(found.data.hint())
	elif not _player.state.has_room(found.data.drop, found.data.drop_max):
		_player.said.emit("Your inventory is full.")
	else:
		target = found
		tool = best
		_elapsed = 0.0
		_needed = found.data.seconds / (best.tool_power if best != null else 1.0)
	return true


func work(delta: float) -> void:
	_elapsed += delta
	target.shake(maxf(cos(_elapsed / CHOP_SECONDS * TAU), 0.0))
	queue_redraw()
	if _elapsed >= _needed:
		var done := target
		cancel()
		var count := done.gather()
		if randf() * 100.0 < _player.powers.total(&"harvest"):
			count *= 2
		_player.state.add_item(done.data.drop, count)
		_player.gathered.emit(done.data.drop, count)
		FloatingText.spawn(_player, "+%d %s" % [count, done.data.drop.display_name],
				done.data.drop.color.lightened(0.3))


func cancel() -> void:
	if target != null:
		target.shake(0.0)
	target = null
	queue_redraw()


## How far the tool is turned away from the target during a chop.
func chop_angle() -> float:
	return -0.5 + 0.7 * cos(_elapsed / CHOP_SECONDS * TAU)


func _resource_at(point: Vector2) -> Harvestable:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collision_mask = Player.WORLD_MASK | Harvestable.PLANT_MASK
	for hit in get_world_2d().direct_space_state.intersect_point(query):
		if hit.collider is Harvestable:
			return hit.collider
	return null


func _in_reach(resource: Harvestable) -> bool:
	return resource.global_position.distance_to(global_position) - resource.radius <= REACH


func _enemy_is_close() -> bool:
	for node in get_tree().get_nodes_in_group("hittable"):
		if node is Enemy and node.is_hunting() \
				and node.global_position.distance_to(global_position) < ENEMY_DISTANCE:
			return true
	return false


func _hint(text: String) -> void:
	if Time.get_ticks_msec() - _last_hint >= HINT_PAUSE_MS:
		_last_hint = Time.get_ticks_msec()
		FloatingText.spawn(_player, text, Color(0.85, 0.85, 0.85))


func _draw() -> void:
	if target == null:
		return
	draw_rect(BAR.grow(1.0), Color(0, 0, 0, 0.8))
	var filled := BAR
	filled.size.x *= clampf(_elapsed / _needed, 0.0, 1.0)
	draw_rect(filled, Color(1.0, 0.8, 0.3))
