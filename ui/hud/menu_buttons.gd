class_name MenuButtons
extends HBoxContainer
## The buttons at the bottom right that open the big screens.

signal pressed(action: StringName)

const BUTTONS: Dictionary[StringName, String] = {
	&"toggle_panel": "Bag [Tab]",
	&"toggle_quests": "Journal [P]",
	&"toggle_map": "Map [M]",
	&"toggle_codex": "Encyclopedia [O]",
}


func setup() -> void:
	add_theme_constant_override("separation", 4)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for action in BUTTONS:
		var button := PanelStyle.button(BUTTONS[action], pressed.emit.bind(action))
		button.add_theme_font_size_override("font_size", 13)
		button.custom_minimum_size.y = 28
		add_child(button)
	set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_right = -12
	offset_left = -12
	offset_bottom = -28
	offset_top = -28


func _process(_delta: float) -> void:
	visible = not get_tree().paused
