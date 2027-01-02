class_name PowerBadge
extends Control
## The power of an item, from 1 to 100, on a golden star.

const SIZE := 46.0
const COLOR := Color(1.0, 0.86, 0.45)

var _power := 0


static func create(item: ItemData) -> PowerBadge:
	var badge := PowerBadge.new()
	badge._power = ItemPower.of(item)
	badge.custom_minimum_size = Vector2(SIZE, SIZE)
	badge.tooltip_text = StatTypes.find(&"power").title
	badge.mouse_filter = Control.MOUSE_FILTER_PASS
	return badge


func _draw() -> void:
	draw_texture_rect(StatTypes.find(&"power").picture(), Rect2(0, 0, SIZE, SIZE), false, Color(0.75, 0.68, 0.6))
	var font := get_theme_default_font()
	var at := Vector2(0, SIZE / 2.0 + 7.0)
	draw_string_outline(font, at, str(_power), HORIZONTAL_ALIGNMENT_CENTER, SIZE, 19, 7, Color(0.1, 0.07, 0.03))
	draw_string(font, at, str(_power), HORIZONTAL_ALIGNMENT_CENTER, SIZE, 19, COLOR)


## Only the number, for the corner of a slot.
static func write_small(canvas: CanvasItem, item: ItemData, at: Vector2, wide: float) -> void:
	var font := ThemeDB.fallback_font if canvas is not Control else (canvas as Control).get_theme_default_font()
	var text := str(ItemPower.of(item))
	canvas.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_RIGHT, wide, 12, 4, Color.BLACK)
	canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_RIGHT, wide, 12, COLOR)
