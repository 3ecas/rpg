class_name ExperienceBar
extends Control
## The thin bar below the action bar, with a mark at every tenth.

const WIDTH := 512.0
const HEIGHT := 16.0

var _experience: Experience


func setup(experience: Experience) -> void:
	_experience = experience
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	offset_left = -WIDTH / 2.0
	offset_right = WIDTH / 2.0
	offset_bottom = -9.0
	offset_top = offset_bottom - HEIGHT
	experience.changed.connect(queue_redraw)


func _draw() -> void:
	draw_style_box(UiStyle.box(&"inset", 4), Rect2(Vector2.ZERO, size))
	var inside := Rect2(Vector2(2, 2), size - Vector2(4, 4))
	var share := clampf(float(_experience.points) / _experience.needed(), 0.0, 1.0)
	var filled := Rect2(inside.position, Vector2(inside.size.x * share, inside.size.y))
	draw_rect(filled, UiStyle.skin.level_bright.darkened(0.35))
	draw_rect(Rect2(filled.position, Vector2(filled.size.x, 4)), UiStyle.skin.level_bright)
	for i in range(1, 10):
		draw_rect(Rect2(inside.position.x + inside.size.x * i / 10.0, 2, 2, inside.size.y), Color(0, 0, 0, 0.5))
	var font := get_theme_default_font()
	var text := "%d / %d XP" % [_experience.points, _experience.needed()]
	draw_string_outline(font, Vector2(0, 12), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, 5, Color.BLACK)
	draw_string(font, Vector2(0, 12), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 12)
