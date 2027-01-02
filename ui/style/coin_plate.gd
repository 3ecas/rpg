class_name CoinPlate
extends Control
## An amount of money in a small frame.

var _amount := 0


func _init() -> void:
	custom_minimum_size = Vector2(120, 30)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_amount(amount: int) -> void:
	_amount = amount
	queue_redraw()


func _draw() -> void:
	draw_style_box(UiStyle.box(&"inset", 4), Rect2(Vector2.ZERO, size))
	Coin.draw(self, Vector2(16, size.y / 2.0), 6.0)
	draw_string(get_theme_default_font(), Vector2(0, size.y / 2.0 + 5), str(_amount), HORIZONTAL_ALIGNMENT_RIGHT, size.x - 10, 15, Coin.COLOR)
