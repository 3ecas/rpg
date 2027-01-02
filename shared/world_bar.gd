class_name WorldBar
extends Node2D
## A thin bar on the screen above something in the world: health, or how far
## some work is.

const THICK := 5.0

var _high := 1.0
var _wide := 40.0
var _share := 1.0
var _color := Color.WHITE


static func create(above: float, wide: float, color: Color) -> WorldBar:
	var bar := WorldBar.new()
	bar._high = above
	bar._wide = wide
	bar._color = color
	bar.top_level = true
	bar.z_index = 5
	bar.visible = false
	return bar


## Full or empty bars that say nothing are hidden with `shown`.
func show_share(share: float, shown := true) -> void:
	visible = shown
	if not is_equal_approx(share, _share):
		_share = share
		queue_redraw()


func set_color(color: Color) -> void:
	_color = color
	queue_redraw()


func _process(_delta: float) -> void:
	if visible and Stage.current != null:
		position = Stage.current.screen_point((get_parent() as Node2D).global_position, _high).round()


func _draw() -> void:
	var box := Rect2(-_wide / 2.0, -THICK / 2.0, _wide, THICK)
	draw_rect(box.grow(1.5), Color(0.04, 0.03, 0.06, 0.88))
	box.size.x *= clampf(_share, 0.0, 1.0)
	draw_rect(box, _color)
	draw_rect(Rect2(box.position, Vector2(box.size.x, 1.5)), _color.lightened(0.45))
