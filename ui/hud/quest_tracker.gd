class_name QuestTracker
extends VBoxContainer
## The quest that the arrow points to and a few others, at the right edge of the
## screen.

const SHOWN := 4
const WIDTH := 300.0
const STORY_COLOR := Color(1.0, 0.72, 0.35)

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
	player.experience.leveled_up.connect(_refresh.unbind(1), CONNECT_DEFERRED)
	_refresh()


func _process(_delta: float) -> void:
	visible = not get_tree().paused


func _refresh() -> void:
	PanelStyle.clear(self)
	var first := _player.quests.current()
	if first != null:
		_add_quest(first)
	for quest in _player.quests.quests().filter(func(each: Quest) -> bool: return each != first).slice(0, SHOWN):
		_add_quest(quest)


func _add_quest(quest: Quest) -> void:
	_add_line(quest.title, 14, STORY_COLOR if quest.is_story else PanelStyle.TITLE_COLOR)
	_add_line(_player.quests.describe(quest), 13, PanelStyle.GOOD_COLOR if _player.quests.is_ready(quest) else Color.WHITE)


func _add_line(message: String, font_size: int, color: Color) -> void:
	var label := PanelStyle.text(message, font_size, color)
	label.custom_minimum_size.x = WIDTH
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 5)
	add_child(label)
