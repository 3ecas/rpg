class_name Chest
extends Trigger
## Opens when touched. Anything that does not fit stays inside for later.

signal emptied

## Array of [ItemData, count] pairs.
var items: Array = []


func touched(player: Player) -> void:
	if items.is_empty():
		return
	var found: Array[String] = []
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
	if items.is_empty():
		emptied.emit()
	queue_redraw()


func _draw() -> void:
	VectorArt.draw_shadow(self, Vector2(0, 6), 17.0)
	draw_texture_rect(VectorArt.picture("places/chest_open" if items.is_empty() else "places/chest", Color(0.66, 0.4, 0.2)), Rect2(-8, -9, 16, 16), false,
			Color(0.75, 0.75, 0.75) if items.is_empty() else Color.WHITE)
