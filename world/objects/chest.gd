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
	var color := Color(0.85, 0.6, 0.2)
	if items.is_empty() and ability == null:
		color = color.darkened(0.6)
	draw_rect(Rect2(-6, -5, 12, 10), color)
