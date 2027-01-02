class_name Gathering
extends Node2D
## Gathers from a tree or rock that was clicked. The player stands still while
## the bar fills, then the material goes straight into the inventory.

## How close to the edge of a resource the player has to stand.
const REACH := 18.0
## With an enemy chasing the player this close, a click always attacks.
const ENEMY_DISTANCE := 60.0
## A click this close to a creature is meant for it.
const AIM_ROOM := 8.0
const CHOP_SECONDS := 0.5
const HINT_PAUSE_MS := 1000
## Above the head, in meters.
const BAR_HEIGHT := 1.85
const BAR_WIDE := 84.0
const CROWN_STEP := 0.6

var target: Harvestable
## The axe or pickaxe in use. Plants need none.
var tool: ItemData

var _player: Player
var _elapsed := 0.0
var _needed := 1.0
var _hovered: Harvestable
var _last_hint := -HINT_PAUSE_MS
var _bar := WorldBar.create(BAR_HEIGHT, BAR_WIDE, Color(1.0, 0.8, 0.3))


func _init(player: Player) -> void:
	_player = player
	add_child(_bar)


func is_active() -> bool:
	return target != null


## Outlines the resource under the mouse when it is close enough to gather.
func hover(point: Vector2) -> void:
	var found := _resource_at(point)
	if found != null and not is_in_reach(found):
		found = null
	if found != _hovered:
		if _hovered != null:
			_hovered.set_highlighted(false)
		_hovered = found
		if _hovered != null:
			_hovered.set_highlighted(true)


## Returns true if the click was meant for a resource, so it is not an attack.
## From afar the player walks there first.
func click(point: Vector2) -> bool:
	var found := _resource_at(point)
	if found == null or enemy_is_close() or _enemy_is_at(point):
		return false
	if is_in_reach(found):
		begin(found)
	elif _can_gather(found):
		_player.walking.visit(found)
	return true


func begin(found: Harvestable) -> void:
	if enemy_is_close() or not _can_gather(found):
		return
	target = found
	tool = _player.state.best_tool(found.data.tool)
	_elapsed = 0.0
	_needed = found.data.seconds / (tool.tool_power if tool != null else 1.0)
	_player.view.take_tool(tool)


## Says why not.
func _can_gather(found: Harvestable) -> bool:
	var best := _player.state.best_tool(found.data.tool)
	if best == null and found.data.tool != ItemData.Tool.NONE:
		_hint(found.data.hint())
	elif not _player.state.has_room(found.data.drop, found.data.drop_max):
		_player.said.emit("Your inventory is full.")
	else:
		return true
	return false


func work(delta: float) -> void:
	var beats := int(_elapsed / CHOP_SECONDS)
	_elapsed += delta
	if int(_elapsed / CHOP_SECONDS) > beats:
		target.chip(_player.global_position)
	target.shake(maxf(cos(_elapsed / CHOP_SECONDS * TAU), 0.0), _player.global_position)
	_bar.show_share(_elapsed / _needed)
	if _elapsed >= _needed:
		var done := target
		cancel()
		var count := done.gather()
		if randf() * 100.0 < _player.powers.total(&"harvest"):
			count *= 2
		_player.state.add_item(done.data.drop, count)
		_player.gathered.emit(done.data.drop, count)
		Effects.burst(&"motes", _player.global_position, 1.0, done.data.drop.color.lightened(0.3))
		FloatingText.spawn(_player, "+%d %s" % [count, done.data.drop.display_name],
				done.data.drop.color.lightened(0.3))


func cancel() -> void:
	if target != null:
		target.shake(0.0)
	if target != null:
		target = null
		_player.view.take_tool(null)
	_bar.show_share(0.0, false)


## The one that stands at this point, or a tree that is seen in front of it.
func _resource_at(point: Vector2) -> Harvestable:
	var found := _standing_at(point)
	var high := CROWN_STEP
	while found == null and high <= Harvestable.TREE_HEIGHT:
		found = _standing_at(Stage.current.under(point, high))
		if found != null and not found.is_tree():
			found = null
		high += CROWN_STEP
	return found


func _standing_at(point: Vector2) -> Harvestable:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collision_mask = Player.WORLD_MASK | Harvestable.PLANT_MASK
	for hit in get_world_2d().direct_space_state.intersect_point(query):
		if hit.collider is Harvestable:
			return hit.collider
	return null


func is_in_reach(resource: Harvestable) -> bool:
	return resource.global_position.distance_to(global_position) - resource.radius <= REACH


func _enemy_is_at(point: Vector2) -> bool:
	return get_tree().get_nodes_in_group("hittable").any(func(node: Node) -> bool:
		return node is Enemy and node.global_position.distance_to(point) < node.radius + AIM_ROOM)


func enemy_is_close() -> bool:
	for node in get_tree().get_nodes_in_group("hittable"):
		if node is Enemy and node.is_hunting() \
				and node.global_position.distance_to(global_position) < ENEMY_DISTANCE:
			return true
	return false


func _hint(text: String) -> void:
	if Time.get_ticks_msec() - _last_hint >= HINT_PAUSE_MS:
		_last_hint = Time.get_ticks_msec()
		FloatingText.spawn(_player, text, Color(0.85, 0.85, 0.85))
