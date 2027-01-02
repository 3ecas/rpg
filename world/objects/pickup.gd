class_name Pickup
extends Trigger
## An item on the floor.

signal taken

var item: ItemData
var count := 1
## Seconds until it disappears. Zero means never.
var lifetime := 0.0


## For loot that appears during play.
static func drop(parent: Node, what: ItemData, how_many: int, at: Vector2) -> void:
	var pickup := Pickup.new()
	pickup.item = what
	pickup.count = how_many
	pickup.lifetime = 90.0
	pickup.position = at
	parent.add_child.call_deferred(pickup)


func touched(player: Player) -> void:
	var left := player.state.add_item(item, count)
	if left < count:
		player.said.emit("Picked up %s." % item.display_name)
	if left == 0:
		taken.emit()
		queue_free()
	else:
		count = left
		player.said.emit("Your inventory is full.")


func _process(delta: float) -> void:
	if lifetime > 0.0:
		lifetime -= delta
		if lifetime <= 0.0:
			queue_free()
	queue_redraw()


func _draw() -> void:
	var bob := sin(Time.get_ticks_msec() / 300.0) * 1.2
	VectorArt.draw_shadow(self, Vector2(0, 7), 10.0)
	VectorArt.draw(self, item, Rect2(-7, -8 + bob, 14, 14))
