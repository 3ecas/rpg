class_name Shapes
## The plain shapes that creatures, trees and rocks are drawn with.


static func draw(canvas: CanvasItem, shape: EnemyData.Shape, r: float, color: Color, outline := Color.TRANSPARENT) -> void:
	if shape == EnemyData.Shape.CIRCLE:
		canvas.draw_circle(Vector2.ZERO, r, color)
		if outline.a > 0.0:
			canvas.draw_arc(Vector2.ZERO, r, 0.0, TAU, 32, outline, 1.0)
		return
	var corners := points(shape, r)
	canvas.draw_colored_polygon(corners, color)
	if outline.a > 0.0:
		corners.append(corners[0])
		canvas.draw_polyline(corners, outline, 1.0)


static func points(shape: EnemyData.Shape, r: float) -> PackedVector2Array:
	match shape:
		EnemyData.Shape.TRIANGLE:
			return PackedVector2Array([Vector2(0, -r * 1.15), Vector2(r * 1.1, r * 0.9), Vector2(-r * 1.1, r * 0.9)])
		EnemyData.Shape.SQUARE:
			return PackedVector2Array([Vector2(-r, -r), Vector2(r, -r), Vector2(r, r), Vector2(-r, r)])
		EnemyData.Shape.DIAMOND:
			return PackedVector2Array([Vector2(0, -r * 1.3), Vector2(r * 1.3, 0), Vector2(0, r * 1.3), Vector2(-r * 1.3, 0)])
		EnemyData.Shape.STAR:
			return _ring(10, r * 1.3, r * 0.65)
		EnemyData.Shape.HEXAGON:
			return _ring(6, r * 1.1, r * 1.1)
	return _ring(16, r, r)


static func _ring(count: int, outer: float, inner: float) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for i in count:
		ring.append(Vector2.from_angle(i * TAU / count - PI / 2.0) * (outer if i % 2 == 0 else inner))
	return ring
