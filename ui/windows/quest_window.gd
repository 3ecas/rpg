class_name QuestWindow
extends StationWindow
## Talking to a person: quests to hand in first, then new and running ones.

const WIDTH := 560.0

var _list: VBoxContainer


func _build() -> void:
	_list = _add_list("", WIDTH)
	_player.quests.changed.connect(_refresh, CONNECT_DEFERRED)


func _fill() -> void:
	_clear(_list)
	var person: Person = (_station as Npc).person
	var quest_log := _player.quests
	_list.add_child(_text("%s of %s" % [person.role, person.site.title], 13, Color(0.7, 0.7, 0.77)))
	var shown := 1
	for quest in quest_log.quests():
		if quest.receiver == person.id and quest_log.is_ready(quest):
			_add_quest(quest, "Hand in", quest_log.finish.bind(quest))
			shown += 1
	for quest in person.quests:
		if quest_log.can_take(quest):
			_add_quest(quest, "Accept", quest_log.take.bind(quest))
			shown += 1
	for quest in person.quests:
		if quest_log.active.has(quest.id) and not (quest.receiver == person.id and quest_log.is_ready(quest)):
			_add_quest(quest, "", Callable())
			shown += 1
	if shown == 1:
		_list.add_child(_text(_small_talk(person), 15, Color.WHITE))


func _add_quest(quest: Quest, button_text: String, pressed: Callable) -> void:
	_list.add_child(HSeparator.new())
	var header := HBoxContainer.new()
	var title := _text("%s%s  (Lv %d)" % ["Story: " if quest.is_story else "", quest.title, quest.level], 16, PanelStyle.TITLE_COLOR)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	if button_text != "":
		var button := Button.new()
		button.text = button_text
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(pressed)
		header.add_child(button)
	_list.add_child(header)
	_list.add_child(_text(quest.words(_player.faction), 14, Color(0.9, 0.9, 0.93)))
	_list.add_child(_text(quest.describe_goal(_player.quests.progress(quest)), 14, Color(0.6, 0.85, 1.0)))
	_list.add_child(_text(quest.describe_rewards(), 13, Color(0.75, 0.9, 0.7)))


func _small_talk(person: Person) -> String:
	var waiting := INF
	for quest in person.quests:
		if not _player.quests.done.has(quest.id):
			waiting = minf(waiting, quest.level)
	if waiting > _player.experience.level + 1 and waiting < INF:
		return "Come back when you are stronger. I may have work for you at level %d." % int(waiting - 1)
	return "Safe roads, friend. %s owes you a lot." % person.site.title if waiting == INF else "Safe roads, friend. Nothing new right now."


func _text(message: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 200
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
