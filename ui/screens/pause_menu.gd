class_name PauseMenu
extends PanelContainer
## Opened with Esc.

signal resume_pressed
signal save_pressed
signal title_pressed
signal skin_chosen(skin: UiSkin)


func setup(player: Player) -> void:
	PanelStyle.dress(self)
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
	column.add_child(HSeparator.new())
	var settings := SettingsBox.new()
	settings.setup()
	column.add_child(settings)
	column.add_child(HSeparator.new())
	var look := PanelStyle.text("Look of the screen", 14, PanelStyle.TITLE_COLOR)
	look.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(look)
	var skins := GridContainer.new()
	skins.columns = 2
	column.add_child(skins)
	var group := ButtonGroup.new()
	for skin in UiStyle.skins():
		var button := PanelStyle.button(skin.display_name, skin_chosen.emit.bind(skin))
		button.toggle_mode = true
		button.button_group = group
		button.set_pressed_no_signal(skin == UiStyle.skin)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 13)
		skins.add_child(button)
	var help := PanelStyle.text("The game also saves by itself every 30 seconds.", 12, PanelStyle.DIM_COLOR)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(help)
