class_name EndingScreen
extends VBoxContainer
## Shown on death and on escape, with a button to start over.


func setup(title: String, button_text: String) -> void:
	add_theme_constant_override("separation", 20)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", 40)
	add_child(label)
	var button := Button.new()
	button.text = button_text
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(_restart)
	add_child(button)


func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
