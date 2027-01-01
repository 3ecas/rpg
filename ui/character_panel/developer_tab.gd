class_name DeveloperTab
extends ScrollContainer
## Shortcuts for testing. world/developer_tools.gd decides what is in here, and
## only adds it in debug builds, so an exported release does not have it.


## Section title -> button text -> what it does.
static func create(sections: Dictionary[String, Dictionary]) -> DeveloperTab:
	var tab := DeveloperTab.new()
	tab.name = "Developer"
	tab.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 8)
	tab.add_child(column)
	for section in sections:
		var title := Label.new()
		title.text = section
		title.add_theme_color_override("font_color", PanelStyle.TITLE_COLOR)
		column.add_child(title)
		var grid := GridContainer.new()
		grid.columns = 3
		column.add_child(grid)
		for text: String in sections[section]:
			var button := Button.new()
			button.text = text
			button.focus_mode = Control.FOCUS_NONE
			button.custom_minimum_size = Vector2(206, 32)
			button.add_theme_font_size_override("font_size", 13)
			button.pressed.connect(sections[section][text])
			grid.add_child(button)
	return tab
