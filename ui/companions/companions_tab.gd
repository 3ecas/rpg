class_name CompanionsTab
extends MarginContainer
## Everyone the player has caught. Choose who walks along here.

var _player: Player
var _title: Label
var _list: VBoxContainer
## The companion whose Release button was pressed once.
var _sure: Companion


func setup(player: Player) -> void:
	_player = player
	name = "Companions"
	add_theme_constant_override("margin_left", 24)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	add_child(column)
	_title = Label.new()
	_title.add_theme_color_override("font_color", PanelStyle.TITLE_COLOR)
	column.add_child(_title)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(620, 340)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)
	var help := Label.new()
	help.text = "Weaken a creature, point at it and use a snare from slots 1 to 4.\nPress G to call your companions or send them away."
	help.add_theme_font_size_override("font_size", 13)
	help.add_theme_color_override("font_color", Color(0.68, 0.68, 0.75))
	column.add_child(help)
	visibility_changed.connect(_refresh)
	player.companions.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	if not is_visible_in_tree():
		_sure = null
		return
	var companions := _player.companions
	_title.text = "Companions %d / %d      Walking with you %d / %d" % [
			companions.all.size(), Scaling.BALANCE.companion_room, companions.chosen().size(), companions.places()]
	for row in _list.get_children():
		_list.remove_child(row)
		row.queue_free()
	for companion in companions.all:
		_list.add_child(_create_row(companion))


func _create_row(companion: Companion) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(CompanionIcon.new(companion))
	var text := Label.new()
	var experience := companion.experience
	text.text = "%s   Lv %d\nHealth %d / %d    Damage %d    XP %d / %d" % [companion.title(), experience.level,
			companion.health, companion.max_health(), companion.damage(), experience.points, experience.needed()]
	if companion.rest_left > 0.0:
		text.text += "\nResting, %d s" % ceili(companion.rest_left)
	text.add_theme_font_size_override("font_size", 14)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	_add_button(row, "Send away" if companion.is_chosen else "Take along", func() -> void:
		_player.companions.choose(companion, not companion.is_chosen))
	_add_button(row, "Sure?" if companion == _sure else "Release", func() -> void:
		if _sure == companion:
			_player.companions.release(companion)
		else:
			_sure = companion
			_refresh())
	return row


func _add_button(row: HBoxContainer, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(96, 32)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# The rows are made anew by this press, so let it finish first.
	button.pressed.connect(action, CONNECT_DEFERRED)
	row.add_child(button)
