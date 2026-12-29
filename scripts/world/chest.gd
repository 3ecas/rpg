class_name Chest
extends Trigger
## Opens when touched. Anything that does not fit stays inside for later.

## Array of [ItemData, count] pairs.
var items: Array = []
var ability: AbilityData


func touched(player: Player) -> void:
	if items.is_empty() and ability == null:
		return
	var found: Array[String] = []
	if ability != null:
		player.state.learn(ability)
		found.append("%s (new ability)" % ability.display_name)
		ability = null
	var left_over: Array = []
	for entry in items:
		var left: int = player.state.add_item(entry[0], entry[1])
		if left < entry[1]:
			found.append(entry[0].display_name)
		if left > 0:
			left_over.append([entry[0], left])
	items = left_over
	var text := "Your inventory is full." if found.is_empty() else "Found: %s." % ", ".join(found)
	player.said.emit(text)
	queue_redraw()


func _draw() -> void:
	var wood := Color(0.55, 0.35, 0.18)
	draw_rect(Rect2(-7, -2, 14, 8), wood)
	if items.is_empty() and ability == null:
		draw_rect(Rect2(-7, -7, 14, 3), wood.darkened(0.3))
		draw_rect(Rect2(-6, -4, 12, 3), Color(0.1, 0.07, 0.05))
	else:
		draw_rect(Rect2(-7, -6, 14, 4), wood.lightened(0.15))
		draw_rect(Rect2(-1, -3, 3, 4), Color(0.95, 0.8, 0.3))
