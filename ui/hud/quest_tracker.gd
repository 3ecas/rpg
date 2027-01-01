class_name QuestTracker
extends VBoxContainer
## The first few quests at the right edge of the screen.

const SHOWN := 5
const WIDTH := 290.0

var _player: Player


func setup(player: Player) -> void:
	_player = player
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -WIDTH - 20.0
	offset_right = -20.0
	offset_top = 110
	add_theme_constant_override("separation", 1)
	player.quests.changed.connect(_refresh, CONNECT_DEFERRED)
	_refresh()


func _process(_delta: float) -> void:
	visible = not get_tree().paused


func _refresh() -> void:
	for row in get_children():
		remove_child(row)
		row.queue_free()
	for quest in _player.quests.quests().slice(0, SHOWN):
		_add_line(quest.title, 14, PanelStyle.TITLE_COLOR)
		if _player.quests.is_ready(quest) and quest.goal != Quest.Goal.TALK:
			_add_line("Return to %s" % People.find(quest.receiver).site.title, 13, Color(0.6, 1.0, 0.6))
		else:
			_add_line(quest.describe_goal(_player.quests.progress(quest)), 13, Color.WHITE)


func _add_line(message: String, font_size: int, color: Color) -> void:
	var label := Label.new()
	label.text = message
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 5)
	add_child(label)
