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
