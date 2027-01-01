class_name CompanionIcon
extends Control
## The shape and color of a companion.

var _companion: Companion


func _init(companion: Companion) -> void:
	_companion = companion
	custom_minimum_size = Vector2(44, 44)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_set_transform(size / 2.0)
	var outline := Color(1.0, 0.85, 0.3) if _companion.is_elite else Color(0, 0, 0, 0.6)
	Shapes.draw(self, _companion.data.shape, 15.0, _companion.data.color, outline)
