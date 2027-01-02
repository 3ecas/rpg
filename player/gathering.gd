class_name Gathering
extends Node2D
## Gathers from a tree or rock that was clicked. The player stands still while
## the bar fills, then the material goes straight into the inventory.

## How close to the edge of a resource the player has to stand.
const REACH := 18.0
## With an enemy chasing the player this close, nobody gathers.
const ENEMY_DISTANCE := 60.0
const CHOP_SECONDS := 0.5
const HINT_PAUSE_MS := 1000
## Above the head, in meters.
const BAR_HEIGHT := 1.85
const BAR_WIDE := 84.0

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


## Outlines the resource under the mouse.
func hover(found: Harvestable) -> void:
	if found != _hovered:
		if is_instance_valid(_hovered):
			_hovered.set_highlighted(false)
		_hovered = found
		if _hovered != null:
			_hovered.set_highlighted(true)

func begin(found: Harvestable) -> void:
	if enemy_is_close() or not can_gather(found):
		return
	target = found
	tool = _player.state.best_tool(found.data.tool)
	_elapsed = 0.0
	_needed = found.data.seconds / (tool.tool_power if tool != null else 1.0)
	_player.view.take_tool(tool)


## Says why not, if it can not.
func can_gather(found: Harvestable) -> bool:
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


func is_in_reach(resource: Harvestable) -> bool:
	return resource.global_position.distance_to(global_position) - resource.radius <= REACH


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
