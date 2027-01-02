class_name StarSky
extends Control
## The night behind the title: a hollow star over black hills.

const STARS := 170
const SHARDS := 12

var _time := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for i in 24:
		var share := i / 24.0
		draw_rect(Rect2(0, size.y * share, size.x, size.y / 24.0 + 1.0), Color(0.02, 0.02, 0.05).lerp(Color(0.16, 0.07, 0.17), share * share))
	for i in STARS:
		var at := Vector2(fposmod(i * 0.754877, 1.0) * size.x, fposmod(i * 0.569840, 1.0) * size.y * 0.8).snapped(Vector2(2, 2))
		var glow := 0.35 + 0.35 * sin(_time * (0.5 + i % 5 * 0.3) + i)
		draw_rect(Rect2(at, Vector2(2, 2) * (2 if i % 17 == 0 else 1)), Color(0.9, 0.88, 1.0, glow))
	var middle := Vector2(size.x / 2.0, size.y * 0.17)
	for i in range(5, 0, -1):
		draw_circle(middle, 46.0 + i * 22.0, Color(0.6, 0.35, 0.9, 0.035))
	draw_arc(middle, 52.0, 0.0, TAU, 64, Color(0.95, 0.85, 1.0, 0.85), 4.0)
	draw_circle(middle, 49.0, Color(0.01, 0.01, 0.03))
	for i in SHARDS:
		var way := Vector2.from_angle(i * TAU / SHARDS + _time * 0.05)
		var at := middle + way * (84.0 + 6.0 * sin(_time + i))
		var side := way.orthogonal() * 4.0
		draw_colored_polygon(PackedVector2Array([at + way * 13.0, at + side, at - way * 8.0, at - side]), Color(0.85, 0.75, 1.0, 0.9))
	for layer in 3:
		# The corners lie below the screen, so the hills never cross the bottom.
		var hills := PackedVector2Array([Vector2(0, size.y + 80.0)])
		for x in range(0, int(size.x) + 24, 24):
			hills.append(Vector2(x, size.y * (0.8 + layer * 0.07) - 34.0 * sin(x * 0.006 + layer * 2.1) - 16.0 * sin(x * 0.017 + layer)))
		hills.append(Vector2(size.x + 24.0, size.y + 80.0))
		draw_colored_polygon(hills, Color(0.07, 0.045, 0.1).darkened(layer * 0.35))
