class_name Journal
extends PanelContainer
## The quest journal, opened with P. The list is on the left, and the chosen
## quest on the right.

signal close_pressed

enum Page { STORY, TASKS, FINISHED }

const PAGE_NAMES: Array[String] = ["Story", "Tasks", "Finished tasks"]
const LIST_WIDTH := 300.0
const TEXT_WIDTH := 430.0
const HEIGHT := 400.0

var _player: Player
var _page := Page.STORY
var _chosen: Quest
var _title: Label
var _tabs: HBoxContainer
var _list: VBoxContainer
var _details: VBoxContainer


func setup(player: Player) -> void:
	_player = player
	add_theme_stylebox_override("panel", PanelStyle.create())
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	offset_left = 0
	offset_right = 0
	offset_top = 84
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	_title = PanelStyle.text("", 20, PanelStyle.TITLE_COLOR)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	header.add_child(PanelStyle.button("Close (P)", close_pressed.emit))
	_tabs = HBoxContainer.new()
	column.add_child(_tabs)
	for page in PAGE_NAMES.size():
		var tab := PanelStyle.button(PAGE_NAMES[page], _open_page.bind(page))
		tab.toggle_mode = true
		_tabs.add_child(tab)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	column.add_child(row)
	_list = _scroll(row, LIST_WIDTH)
	_details = _scroll(row, TEXT_WIDTH)
	visibility_changed.connect(_on_shown)
	player.quests.changed.connect(_refresh, CONNECT_DEFERRED)


func _scroll(parent: Control, width: float) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(width, HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	parent.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 3)
	scroll.add_child(list)
	return list


## Always opens with what is going on right now.
func _on_shown() -> void:
	if visible:
		_chosen = _player.quests.current()
		_page = Page.STORY if _chosen == null or _chosen.is_story else Page.TASKS
		_refresh()
		_scroll_to_chosen.call_deferred()


func _scroll_to_chosen() -> void:
	# The list needs a moment to find its size.
	await get_tree().process_frame
	for entry in _list.get_children():
		if entry is Button and not entry.flat:
			(_list.get_parent() as ScrollContainer).ensure_control_visible(entry)


func _open_page(page: Page) -> void:
	_page = page
	_chosen = null
	_refresh()


func _refresh() -> void:
	if not visible:
		return
	var quest_log := _player.quests
	var story_done := StoryWriter.path.filter(func(quest: Quest) -> bool: return quest_log.done.has(quest.id)).size()
	_title.text = "Journal     Story %d of %d     Tasks %d/%d" % [story_done, StoryWriter.path.size(),
			quest_log.quests().filter(func(quest: Quest) -> bool: return not quest.is_story).size(), QuestLog.MAX_ACTIVE]
	for i in _tabs.get_child_count():
		(_tabs.get_child(i) as Button).set_pressed_no_signal(i == _page)
	PanelStyle.clear(_list)
	match _page:
		Page.STORY:
			_list_story()
		Page.TASKS:
			_list_tasks(quest_log.quests().filter(func(quest: Quest) -> bool: return not quest.is_story),
					"No tasks yet. Look for people with a \"!\" above them in towns and villages.")
		Page.FINISHED:
			var finished: Array[Quest] = []
			for id: StringName in quest_log.done:
				var quest := QuestBook.find(id)
				if quest != null and not quest.is_story:
					finished.append(quest)
			_list_tasks(finished, "Nothing finished yet.")
	_show_details()


## Chapters that were not reached yet only show their level.
func _list_story() -> void:
	var quest_log := _player.quests
	var next := quest_log.next_story()
	if _chosen == null:
		_chosen = next if next != null else StoryWriter.last()
	var region: RegionData = null
	var chapter := 0
	for quest in StoryWriter.path:
		var is_known := quest == next or quest_log.done.has(quest.id)
		if quest.region != region:
			region = quest.region
			chapter += 1
			var heading := "%d. %s" % [chapter, region.story_title] if is_known else "%d. Level %d to %d" % [chapter, region.levels.x, region.levels.y]
			_list.add_child(PanelStyle.text(heading, 15, PanelStyle.TITLE_COLOR if is_known else PanelStyle.DIM_COLOR))
		if is_known:
			_add_entry(quest, PanelStyle.DIM_COLOR if quest != next else PanelStyle.GOOD_COLOR)


func _list_tasks(quests: Array, empty_text: String) -> void:
	if quests.is_empty():
		_list.add_child(PanelStyle.text(empty_text, 14, PanelStyle.DIM_COLOR))
		return
	if _chosen == null or _chosen not in quests:
		_chosen = quests[0]
	for quest: Quest in quests:
		_add_entry(quest, PanelStyle.GOOD_COLOR if _player.quests.is_ready(quest) else PanelStyle.TEXT_COLOR)


func _add_entry(quest: Quest, color: Color) -> void:
	var entry := PanelStyle.button(quest.title, func() -> void:
		_chosen = quest
		_refresh())
	entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
	entry.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	entry.flat = quest != _chosen
	entry.custom_minimum_size.y = 26
	entry.add_theme_font_size_override("font_size", 14)
	entry.add_theme_color_override("font_color", color)
	_list.add_child(entry)


func _show_details() -> void:
	PanelStyle.clear(_details)
	if _chosen == null:
		return
	var quest := _chosen
	var quest_log := _player.quests
	_details.add_child(PanelStyle.text(quest.title, 20, PanelStyle.TITLE_COLOR))
	_details.add_child(PanelStyle.text("%s, level %d" % [quest.region.display_name, quest.level], 13, PanelStyle.DIM_COLOR))
	var giver := People.find(quest.giver)
	if giver != null:
		_details.add_child(PanelStyle.text("%s, %s" % [giver.display_name, giver.site.title], 13, PanelStyle.DIM_COLOR))
	_details.add_child(HSeparator.new())
	var is_known := quest_log.active.has(quest.id) or quest_log.done.has(quest.id)
	# The words belong to the person, so they wait until the two have met.
	var words := quest.words(_player.faction) if is_known else "The story goes on from here."
	_details.add_child(PanelStyle.text(words, 15, PanelStyle.TEXT_COLOR))
	_details.add_child(HSeparator.new())
	_details.add_child(PanelStyle.text(quest_log.describe(quest), 16, PanelStyle.GOOD_COLOR if quest_log.is_ready(quest) else PanelStyle.GOAL_COLOR))
	if quest_log.done.has(quest.id):
		return
	_details.add_child(PanelStyle.text(quest.describe_rewards(), 13, PanelStyle.GOOD_COLOR))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_details.add_child(row)
	if quest_log.current() != quest:
		row.add_child(PanelStyle.button("Follow with the arrow", quest_log.track.bind(quest)))
	else:
		row.add_child(PanelStyle.text("The arrow points here.", 13, PanelStyle.DIM_COLOR))
	if quest_log.active.has(quest.id) and not quest.is_story:
		row.add_child(PanelStyle.button("Abandon", quest_log.drop.bind(quest)))
