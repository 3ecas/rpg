class_name PanelStyle
## The look shared by every window, and the small parts they are made of.

const TITLE_COLOR := Color(0.95, 0.85, 0.55)
const TEXT_COLOR := Color(0.9, 0.9, 0.93)
const DIM_COLOR := Color(0.68, 0.68, 0.75)
const GOOD_COLOR := Color(0.6, 1.0, 0.6)
const BAD_COLOR := Color(1.0, 0.5, 0.45)
const GOAL_COLOR := Color(0.6, 0.85, 1.0)


static func create() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.16, 0.21, 0.97)
	style.border_color = Color(0.45, 0.42, 0.5)
	style.set_border_width_all(2)
	style.set_content_margin_all(14)
	return style


## Text that breaks into lines where the room ends.
static func text(message: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 150
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


static func button(label: String, pressed: Callable) -> Button:
	var made := Button.new()
	made.text = label
	made.focus_mode = Control.FOCUS_NONE
	made.custom_minimum_size.y = 32
	# Many buttons lead to a new list, so the press has to end first.
	made.pressed.connect(pressed, CONNECT_DEFERRED)
	return made


static func clear(list: Node) -> void:
	for row in list.get_children():
		list.remove_child(row)
		row.queue_free()
