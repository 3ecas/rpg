class_name CreatureArt
## Draws a creature from art/creatures/ around its position.

## The picture is this much wider than the body that collides.
const WIDTH := 1.72
const FOOT := 1.25


## How far a creature with this body reaches up.
static func top(radius: float) -> float:
	return radius * (WIDTH * 2.0 - FOOT)


## `ring` is the color of the circle it stands in, for elites, soldiers and companions.
## `step` runs from 0 to 1 and back while it walks.
static func draw(canvas: CanvasItem, data: EnemyData, radius: float, ring := Color.TRANSPARENT, tint := Color.WHITE, looks_left := false, step := 0.0) -> void:
	var half := radius * WIDTH
	if ring.a > 0.0:
		canvas.draw_set_transform(Vector2(0, radius * 1.05), 0.0, Vector2(1.0, 0.42))
		canvas.draw_circle(Vector2.ZERO, radius * 1.65, Color(ring, 0.28))
		canvas.draw_arc(Vector2.ZERO, radius * 1.65, 0.0, TAU, 32, ring, 1.1)
	VectorArt.draw_shadow(canvas, Vector2(0, radius * 1.05), radius * 2.5)
	canvas.draw_set_transform(Vector2(0, radius * FOOT - half - absf(step) * radius * 0.22), step * 0.07, Vector2(-1.0 if looks_left else 1.0, 1.0))
	canvas.draw_texture_rect(VectorArt.picture("creatures/%s" % data.look, data.color), Rect2(-half, -half, half * 2.0, half * 2.0), false, tint)
	canvas.draw_set_transform(Vector2.ZERO)


## A swing between -1 and 1 for something that moves, and 0 when it stands.
static func step_of(velocity: Vector2, offset := 0) -> float:
	return sin(Time.get_ticks_msec() * 0.011 + offset) if velocity.length_squared() > 60.0 else 0.0


## The bar above something that is hurt.
static func draw_health(canvas: CanvasItem, radius: float, share: float, color: Color) -> void:
	var width := radius * 2.0 + 5.0
	var from := Vector2(-width / 2.0, -top(radius) - 2.0)
	canvas.draw_line(from, from + Vector2(width, 0), Color(0.05, 0.03, 0.08, 0.85), 3.0)
	canvas.draw_line(from + Vector2(0.7, 0), from + Vector2(0.7 + (width - 1.4) * share, 0), color, 1.7)
