class_name MenuButtons
extends HBoxContainer
## The buttons at the bottom right that open the big screens.

signal pressed(action: StringName)

const SIZE := 42.0
## Action -> name, key and a picture in art/ui/.
const BUTTONS: Dictionary[StringName, Dictionary] = {
	&"toggle_panel": {"name": "Bag", "key": "Tab", "icon": &"bag"},
	&"toggle_quests": {"name": "Journal", "key": "P", "icon": &"journal"},
	&"toggle_map": {"name": "Map", "key": "M", "icon": &"map"},
	&"toggle_codex": {"name": "Encyclopedia", "key": "O", "icon": &"codex"},
	&"ui_cancel": {"name": "Menu", "key": "Esc", "icon": &"menu"},
}

func setup() -> void:
	add_theme_constant_override("separation", 3)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for action in BUTTONS:
		var button := PanelStyle.button("", pressed.emit.bind(action))
		button.name = BUTTONS[action].name
		button.tooltip_text = "%s (%s)" % [BUTTONS[action].name, BUTTONS[action].key]
		button.custom_minimum_size = Vector2(SIZE, SIZE)
		button.draw.connect(_draw_button.bind(button, action))
		add_child(button)
	set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_right = -10
	offset_left = -10
	offset_bottom = -10
	offset_top = -10


func _process(_delta: float) -> void:
	visible = not get_tree().paused


func _draw_button(button: Button, action: StringName) -> void:
	button.draw_texture_rect(UiArt.texture(BUTTONS[action].icon), Rect2(7, 4, 28, 28), false)
	var font := button.get_theme_default_font()
	button.draw_string_outline(font, Vector2(0, SIZE - 3), BUTTONS[action].key, HORIZONTAL_ALIGNMENT_RIGHT, SIZE - 4, 11, 5, Color.BLACK)
	button.draw_string(font, Vector2(0, SIZE - 3), BUTTONS[action].key, HORIZONTAL_ALIGNMENT_RIGHT, SIZE - 4, 11, UiStyle.BUTTON_TEXT)
