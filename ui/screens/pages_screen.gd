class_name PagesScreen
extends ColorRect
## Tells a part of the story over the whole screen, one page at a time.

signal finished

const WIDTH := 720.0
const FADE_SECONDS := 0.5

var _pages: Array[String] = []
var _page := 0
var _text: Label
var _next: Button


func setup(title: String, pages: Array[String], last_button: String) -> void:
	_pages = pages
	color = Color(0.03, 0.03, 0.06)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = WIDTH
	column.add_theme_constant_override("separation", 30)
	center.add_child(column)
	var heading := PanelStyle.text(title, 30, PanelStyle.TITLE_COLOR)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	_text = PanelStyle.text("", 20, Color(0.92, 0.92, 0.96))
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.custom_minimum_size = Vector2(WIDTH, 200)
	column.add_child(_text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	_next = PanelStyle.button("Next", _turn.bind(last_button))
	row.add_child(_next)
	if pages.size() > 1:
		row.add_child(PanelStyle.button("Skip", finished.emit))
	_show_page(last_button)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_next.pressed.emit()


func _turn(last_button: String) -> void:
	_page += 1
	if _page >= _pages.size():
		finished.emit()
	else:
		_show_page(last_button)


func _show_page(last_button: String) -> void:
	_text.text = _pages[_page]
	_text.modulate.a = 0.0
	create_tween().tween_property(_text, "modulate:a", 1.0, FADE_SECONDS)
	_next.text = last_button if _page == _pages.size() - 1 else "Next"
