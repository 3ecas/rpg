class_name SettingsBox
extends VBoxContainer
## The settings in the menu: a name, how much, and a button on both sides.


func setup() -> void:
	add_theme_constant_override("separation", 6)
	_add_row("Size of the UI", Settings.UI_STEP,
			func() -> float: return Settings.ui_size,
			func(value: float) -> void: Settings.ui_size = value)
	_add_row("Camera distance", Settings.CAMERA_STEP,
			func() -> float: return Settings.camera_distance,
			func(value: float) -> void: Settings.camera_distance = value)


func _add_row(title: String, step: float, read: Callable, change: Callable) -> void:
	var row := HBoxContainer.new()
	add_child(row)
	var label := PanelStyle.text(title, 14, PanelStyle.TEXT_COLOR)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	var amount := PanelStyle.text("", 14, PanelStyle.TITLE_COLOR)
	amount.custom_minimum_size.x = 52
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	amount.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var show_amount := func() -> void: amount.text = "%d%%" % roundi(read.call() * 100.0)
	# The mouse wheel changes the camera too, while the menu is closed.
	visibility_changed.connect(show_amount)
	show_amount.call()
	for way: Array in [["-", -step], ["+", step]]:
		var button := PanelStyle.button(way[0], func() -> void:
			change.call(read.call() + way[1])
			show_amount.call())
		button.name = "%s %s" % [title, "less" if way[1] < 0.0 else "more"]
		button.custom_minimum_size.x = 36
		row.add_child(button)
		if way[1] < 0.0:
			row.add_child(amount)
