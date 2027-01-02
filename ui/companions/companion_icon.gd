class_name CompanionIcon
extends Control
## The picture of a companion.

var _companion: Companion


func _init(companion: Companion) -> void:
	_companion = companion
	custom_minimum_size = Vector2(44, 44)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if _companion.is_elite:
		draw_circle(size / 2.0, size.x / 2.0, Color(1.0, 0.85, 0.3, 0.25))
	draw_texture_rect(VectorArt.picture("creatures/%s" % _companion.data.look, _companion.data.color), Rect2(Vector2.ZERO, size).grow(-2), false)
