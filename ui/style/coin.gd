class_name Coin
## The small gold coin next to every amount of money.

const COLOR := Color(1.0, 0.84, 0.35)


static func draw(canvas: CanvasItem, at: Vector2, radius: float) -> void:
	canvas.draw_circle(at, radius + 1.5, Color(0.2, 0.1, 0.0))
	canvas.draw_circle(at, radius, Color(0.85, 0.58, 0.15))
	canvas.draw_circle(at - Vector2(1, 1), radius * 0.65, COLOR)
