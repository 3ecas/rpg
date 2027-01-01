class_name DeveloperTab
extends MarginContainer
## Shortcuts for testing. The world adds this tab, and only in debug builds,
## so an exported release does not have it.

signal teleport_pressed(at: Vector2)


## `zones` is the button text -> where it goes.
static func create(zones: Dictionary[String, Vector2]) -> DeveloperTab:
	var tab := DeveloperTab.new()
	tab.name = "Developer"
	tab.add_theme_constant_override("margin_left", 24)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	tab.add_child(column)
	var title := Label.new()
	title.text = "Teleport to"
	title.add_theme_color_override("font_color", PanelStyle.TITLE_COLOR)
	column.add_child(title)
	for zone in zones:
		var button := Button.new()
		button.text = zone
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(220, 40)
		button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		button.pressed.connect(func() -> void: tab.teleport_pressed.emit(zones[zone]))
		column.add_child(button)
	return tab
