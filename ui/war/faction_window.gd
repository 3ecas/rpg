class_name FactionWindow
extends ColorRect
## The choice between the two sides, on leaving the cave.

signal chosen(side: StringName)

const CARD_WIDTH := 380.0


func setup() -> void:
	color = Color(0.03, 0.03, 0.06, 0.88)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 22)
	center.add_child(column)
	column.add_child(_text("The world is at war. Choose your side.", 30, PanelStyle.TITLE_COLOR))
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 28)
	column.add_child(cards)
	for faction in Factions.all():
		cards.add_child(_create_card(faction))
	column.add_child(_text("Towns trade with everyone. Out on the roads, enemy soldiers attack you on sight.", 15, Color(0.75, 0.75, 0.8)))


func _create_card(faction: Faction) -> PanelContainer:
	var card := PanelContainer.new()
	var style := PanelStyle.create()
	style.border_color = faction.color
	style.set_content_margin_all(22)
	card.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	card.add_child(column)
	column.add_child(_text(faction.display_name, 28, faction.color))
	column.add_child(_text("The %s" % faction.army, 16, Color.WHITE))
	column.add_child(_text(faction.motto, 16, faction.color.lightened(0.3)))
	var story := _text(faction.text, 15, Color(0.88, 0.88, 0.92))
	story.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(story)
	var button := Button.new()
	button.text = "Fight for %s" % faction.display_name
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = 42
	button.pressed.connect(chosen.emit.bind(faction.id))
	column.add_child(button)
	return card


func _text(message: String, font_size: int, font_color: Color) -> Label:
	var label := Label.new()
	label.text = message
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = CARD_WIDTH
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", font_color)
	return label
