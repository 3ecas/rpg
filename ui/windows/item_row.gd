class_name ItemRow
extends HBoxContainer
## One line in a shop or crafting window: icon, name, stats, details and a button.

var button: Button


static func create(item: ItemData, title: String, details: String, button_text: String,
		enabled: bool, pressed: Callable, shows_stats := false) -> ItemRow:
	var row := ItemRow.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(ItemIcon.create(item))

	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override("separation", 0)
	text.add_child(_line(title, 15, Rarity.of(item.rarity).color if item.rarity > 0 else Color.WHITE))
	if shows_stats:
		var stats := StatChip.flow(180)
		stats.add_child(StatChip.create(&"power", str(ItemPower.of(item)), PowerBadge.COLOR, 12))
		if item.level > 1 and item.kind != ItemData.Kind.MATERIAL:
			stats.add_child(StatChip.create(&"level", str(item.level), Color.WHITE, 12))
		for line in ItemStats.of(item):
			stats.add_child(StatChip.of_line(line, 12))
		text.add_child(stats)
	if details != "":
		var line := _line(details, 12, Color(0.7, 0.7, 0.77))
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size.x = 180
		text.add_child(line)
	row.add_child(text)

	row.button = Button.new()
	row.button.text = button_text
	row.button.disabled = not enabled
	row.button.focus_mode = Control.FOCUS_NONE
	row.button.custom_minimum_size.x = 76
	row.button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.button.pressed.connect(pressed)
	row.add_child(row.button)
	return row


static func _line(message: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = message
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
