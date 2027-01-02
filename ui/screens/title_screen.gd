class_name TitleScreen
extends ColorRect
## The first thing on screen: saved characters to go on with, and empty slots.

signal new_game_pressed(slot: int, hero_name: String)
signal load_pressed(slot: int)

const WIDTH := 620.0
const NAME_LENGTH := 16

var _list: VBoxContainer
## The slot whose Delete button was pressed once.
var _sure := SaveGame.NONE
## The slot that is being given a name.
var _naming := SaveGame.NONE


func setup() -> void:
	color = Color(0.04, 0.04, 0.08)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UiStyle.start()
	Settings.apply_ui_size()
	add_child(StarSky.new())
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 150
	add_child(center)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = WIDTH
	column.add_theme_constant_override("separation", 14)
	center.add_child(column)
	var title := PanelStyle.text("The Hollow Star", 52, PanelStyle.TITLE_COLOR)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var line := PanelStyle.text("Twelve shards. Two armies. One voice in the dark.", 17, Color(0.72, 0.66, 0.9))
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(line)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 10)
	column.add_child(_list)
	var quit := PanelStyle.button("Quit", func() -> void: get_tree().quit())
	quit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(quit)
	_refresh()


func _refresh() -> void:
	PanelStyle.clear(_list)
	for slot in SaveGame.SLOTS:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", PanelStyle.create())
		_list.add_child(card)
		var row := HBoxContainer.new()
		row.custom_minimum_size.y = 46
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)
		var data := SaveGame.read(slot)
		if _naming == slot:
			_fill_naming(row, slot)
		elif data.is_empty():
			_add_text(row, "Empty", "A new story")
			row.add_child(_button("New game", func() -> void:
				_naming = slot
				_refresh()))
		else:
			_fill_saved(row, slot, data)


func _fill_saved(row: HBoxContainer, slot: int, data: Dictionary) -> void:
	var side := Factions.find(data.get("faction", &""))
	var minutes := int(data.get("seconds", 0.0) / 60.0)
	@warning_ignore("integer_division")
	_add_text(row, "%s, level %d" % [data.get("name", "Wanderer"), data.get("level", 1)], "%s%s, %d h %d min" % [
			side.display_name + ", " if side != null else "", data.get("place", ""), minutes / 60, minutes % 60])
	row.add_child(_button("Continue", load_pressed.emit.bind(slot)))
	row.add_child(_button("Sure?" if _sure == slot else "Delete", func() -> void:
		if _sure == slot:
			SaveGame.delete(slot)
			_sure = SaveGame.NONE
		else:
			_sure = slot
		_refresh()))


func _fill_naming(row: HBoxContainer, slot: int) -> void:
	var field := LineEdit.new()
	field.placeholder_text = "Your name"
	field.max_length = NAME_LENGTH
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(field)
	var start := func() -> void:
		var wanted := field.text.strip_edges()
		new_game_pressed.emit(slot, wanted if wanted != "" else "Wanderer")
	field.text_submitted.connect(start.unbind(1))
	row.add_child(_button("Start", start))
	row.add_child(_button("Back", func() -> void:
		_naming = SaveGame.NONE
		_refresh()))
	field.grab_focus.call_deferred()


func _add_text(row: HBoxContainer, title: String, details: String) -> void:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 0)
	column.add_child(PanelStyle.text(title, 18, Color.WHITE))
	column.add_child(PanelStyle.text(details, 13, PanelStyle.DIM_COLOR))
	row.add_child(column)


func _button(text: String, pressed: Callable) -> Button:
	var button := PanelStyle.button(text, pressed)
	button.custom_minimum_size.x = 96
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return button
