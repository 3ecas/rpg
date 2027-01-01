class_name QuestPanel
extends PanelContainer
## Every running quest, opened with P.

signal close_pressed

const SIZE := Vector2(640, 480)

var _player: Player
var _list: VBoxContainer
var _title: Label


func setup(player: Player) -> void:
	_player = player
	add_theme_stylebox_override("panel", PanelStyle.create())
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	offset_left = 0
	offset_right = 0
	offset_top = 84
	var column := VBoxContainer.new()
	add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.add_theme_font_size_override("font_size", 20)
	_title.add_theme_color_override("font_color", PanelStyle.TITLE_COLOR)
	header.add_child(_title)
	var close := Button.new()
	close.text = "Close (P)"
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(close_pressed.emit)
	header.add_child(close)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = SIZE - Vector2(0, 60)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_refresh()
	player.quests.changed.connect(_refresh, CONNECT_DEFERRED)


func _refresh() -> void:
	for row in _list.get_children():
		_list.remove_child(row)
		row.queue_free()
	var quests := _player.quests.quests()
	_title.text = "Quests  %d/%d     Finished %d of %d" % [quests.size(), QuestLog.MAX_ACTIVE,
			_player.quests.done.size(), QuestBook.all().size()]
	if quests.is_empty():
		_add_text("No quests yet. Look for people with a \"!\" above them in towns and villages.", 15, Color.WHITE)
	for quest in quests:
		_add_quest(quest)


func _add_quest(quest: Quest) -> void:
	_list.add_child(HSeparator.new())
	var header := HBoxContainer.new()
	_list.add_child(header)
	var title := _add_text("%s%s  (Lv %d)" % ["Story: " if quest.is_story else "", quest.title, quest.level],
			16, PanelStyle.TITLE_COLOR, header)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var drop := Button.new()
	drop.text = "Abandon"
	drop.focus_mode = Control.FOCUS_NONE
	drop.pressed.connect(_player.quests.drop.bind(quest))
	header.add_child(drop)
	_add_text(quest.text, 13, Color(0.8, 0.8, 0.85))
	var person := People.find(quest.receiver)
	if _player.quests.is_ready(quest):
		_add_text("Done. Return to %s in %s." % [person.display_name, person.site.title], 14, Color(0.6, 1.0, 0.6))
	else:
		_add_text(quest.describe_goal(_player.quests.progress(quest)), 14, Color(0.6, 0.85, 1.0))
	_add_text("%s     %s" % [quest.region.display_name, quest.describe_rewards()], 12, Color(0.7, 0.8, 0.68))


func _add_text(message: String, font_size: int, color: Color, parent: Control = _list) -> Label:
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 200
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label
