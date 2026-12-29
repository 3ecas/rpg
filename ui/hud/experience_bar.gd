class_name ExperienceBar
extends ProgressBar
## Thin bar along the bottom of the screen.

const HEIGHT := 18.0

var _experience: Experience
var _text: Label


func setup(experience: Experience) -> void:
	_experience = experience
	show_percentage = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.09, 0.08, 0.13, 0.95)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.5, 0.33, 0.85)
	add_theme_stylebox_override("background", back)
	add_theme_stylebox_override("fill", fill)

	_text = Label.new()
	_text.add_theme_font_size_override("font_size", 12)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_text)
	_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -HEIGHT
	experience.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	max_value = _experience.needed()
	value = _experience.points
	_text.text = "Level %d     %d / %d XP" % [_experience.level, _experience.points, _experience.needed()]
