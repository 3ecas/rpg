class_name DeathScreen
extends VBoxContainer
## Shown when the player dies. Nothing earned is lost.

signal respawn_pressed


func setup() -> void:
	add_theme_constant_override("separation", 20)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	var label := Label.new()
	label.text = "You died"
	label.add_theme_font_size_override("font_size", 40)
	add_child(label)
	var button := Button.new()
	button.text = "Respawn"
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(respawn_pressed.emit)
	add_child(button)
