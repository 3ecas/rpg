class_name Pickup
extends Trigger
## An item on the floor.

var item: ItemData
var count := 1


func touched(player: Player) -> void:
	var left := player.state.add_item(item, count)
	if left < count:
		player.said.emit("Picked up %s." % item.display_name)
	if left == 0:
		queue_free()
	else:
		count = left
		player.said.emit("Your inventory is full.")


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var bob := roundf(sin(Time.get_ticks_msec() / 300.0))
	draw_rect(Rect2(-5, 5, 10, 2), Color(0, 0, 0, 0.3))
	PlaceholderArt.draw(self, item, Rect2(-6, -7 + bob, 12, 12))
