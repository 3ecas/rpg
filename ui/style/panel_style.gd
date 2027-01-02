class_name PanelStyle
## The look shared by every window, and the small parts they are made of.

const TITLE_COLOR := Color(0.95, 0.85, 0.55)
const TEXT_COLOR := Color(0.9, 0.9, 0.93)
const DIM_COLOR := Color(0.68, 0.68, 0.75)
const GOOD_COLOR := Color(0.6, 1.0, 0.6)
const BAD_COLOR := Color(1.0, 0.5, 0.45)
const GOAL_COLOR := Color(0.6, 0.85, 1.0)


## The plain frame, for cards and small panels.
static func create(margin := 14.0) -> StyleBoxTexture:
	var style := UiStyle.box(&"card", 8, margin, margin, true)
	return style


## The heavy frame of a window, with its ornaments.
static func dress(window: PanelContainer) -> void:
	window.add_theme_stylebox_override("panel", UiStyle.box(&"window", 18, 24.0, 22.0, true))
	window.draw.connect(func() -> void: _draw_ornaments(window))


## A thin colored line inside the frame of a card.
static func outline(card: Control, color: Color, inset := 7.0) -> void:
	card.draw.connect(func() -> void:
		card.draw_rect(Rect2(Vector2.ZERO, card.size).grow(-inset), color, false, 2.0))


static func _draw_ornaments(window: Control) -> void:
	var corner := UiArt.texture(&"corner")
	for side: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var at := Vector2(0.0 if side.x > 0.0 else window.size.x, 0.0 if side.y > 0.0 else window.size.y)
		window.draw_set_transform(at, 0.0, side)
		window.draw_texture(corner, Vector2(-10, -10))
	window.draw_set_transform(Vector2.ZERO)
	var crest := UiArt.texture(&"crest")
	window.draw_texture(crest, Vector2(roundf((window.size.x - crest.get_width()) / 2.0), -24))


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
