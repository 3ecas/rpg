class_name StatChip
extends HBoxContainer
## The icon of a stat and its number. The name shows while the mouse rests on it.

const ICON := 18.0


static func create(stat: StringName, value: String, color := Color.WHITE, font_size := 14) -> StatChip:
	var chip := StatChip.new()
	var data := StatTypes.find(stat)
	chip.add_theme_constant_override("separation", 5)
	chip.tooltip_text = data.title
	# The list around it still scrolls.
	chip.mouse_filter = Control.MOUSE_FILTER_PASS
	var icon := TextureRect.new()
	icon.texture = data.picture()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.custom_minimum_size = Vector2(ICON, ICON)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(icon)
	chip._write(value, color, font_size)
	return chip


## For one line of item_stats.gd, with the difference to another item behind it.
static func of_line(line: Dictionary, font_size := 14) -> StatChip:
	var chip := create(line.stat, ItemStats.write(line), Color.WHITE, font_size)
	var change := ItemStats.write_change(line)
	if change != "":
		chip._write(change, PanelStyle.GOOD_COLOR if line.change > 0.0 else PanelStyle.BAD_COLOR, font_size - 1)
	return chip


## A row that continues on the next line when it is full.
static func flow(wide := 0.0) -> HFlowContainer:
	var row := HFlowContainer.new()
	row.custom_minimum_size.x = wide
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_theme_constant_override("h_separation", 10)
	row.add_theme_constant_override("v_separation", 3)
	return row


func _write(text: String, color: Color, font_size: int) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	add_child(label)
