class_name PauseMenu
extends PanelContainer
## Opened with Esc.

signal resume_pressed
signal save_pressed
signal title_pressed


func setup(player: Player) -> void:
	add_theme_stylebox_override("panel", PanelStyle.create())
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 300
	column.add_theme_constant_override("separation", 10)
	add_child(column)
	var title := PanelStyle.text("Paused", 24, PanelStyle.TITLE_COLOR)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var facts := PanelStyle.text("", 14, PanelStyle.DIM_COLOR)
	facts.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(facts)
	visibility_changed.connect(func() -> void:
		var minutes := int(player.records.seconds / 60.0)
		@warning_ignore("integer_division")
		facts.text = "%s, level %d\nPlayed %d h %d min, %d foes beaten, %d deaths" % [player.hero_name, player.experience.level,
				minutes / 60, minutes % 60, player.records.total_kills(), player.records.deaths])
	column.add_child(PanelStyle.button("Continue", resume_pressed.emit))
	column.add_child(PanelStyle.button("Save", save_pressed.emit))
	column.add_child(PanelStyle.button("Save and go to the title", title_pressed.emit))
	column.add_child(PanelStyle.button("Save and quit", func() -> void:
		save_pressed.emit()
		get_tree().quit()))
	var help := PanelStyle.text("The game also saves by itself every 30 seconds.", 12, PanelStyle.DIM_COLOR)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(help)
