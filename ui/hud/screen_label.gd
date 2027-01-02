class_name ScreenLabel
extends Label
## Outlined text centred across the screen. Base for hints and messages.


func place(font_size: int, y: float) -> void:
	add_theme_font_size_override("font_size", font_size)
	add_theme_constant_override("outline_size", 6)
	add_theme_color_override("font_outline_color", Color.BLACK)
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	offset_top = y


## Counted from the bottom of the screen, for what stands above the bar.
func place_above_bar(font_size: int, up: float) -> void:
	place(font_size, 0.0)
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	grow_vertical = Control.GROW_DIRECTION_END
	offset_top = -up
	offset_bottom = -up
