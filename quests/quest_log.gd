class_name QuestLog
extends RefCounted
## The quests a player has taken and finished.

signal changed
signal said(text: String)
signal finished(quest: Quest)

const MAX_ACTIVE := 20

## Quest id -> kills so far.
var active: Dictionary[StringName, int] = {}
var done: Dictionary[StringName, bool] = {}

var _player: Player


func _init(player: Player) -> void:
	_player = player
	player.killed.connect(_on_killed)
	player.captured.connect(_on_captured)
	player.state.changed.connect(changed.emit)


func quests() -> Array[Quest]:
	var list: Array[Quest] = []
	for id in active:
		list.append(QuestBook.find(id))
	return list


func can_take(quest: Quest) -> bool:
	if active.has(quest.id) or done.has(quest.id) or quest.level > _player.experience.level + 1:
		return false
	# No war to fight at home.
	if quest.is_war() and (_player.faction == &"" or quest.region.faction == _player.faction):
		return false
	for id in quest.after:
		if not done.has(id):
			return false
	return true


func take(quest: Quest) -> void:
	if active.size() >= MAX_ACTIVE:
		said.emit("Your quest log is full.")
		return
	active[quest.id] = 0
	said.emit("New quest: %s" % quest.title)
	changed.emit()


func drop(quest: Quest) -> void:
	active.erase(quest.id)
	changed.emit()


func progress(quest: Quest) -> int:
	if quest.goal == Quest.Goal.COLLECT:
		return mini(_player.state.bag_count(Items.find(quest.target)), quest.count)
	return active.get(quest.id, 0)


func is_ready(quest: Quest) -> bool:
	return active.has(quest.id) and (quest.goal == Quest.Goal.TALK or progress(quest) >= quest.count)


func finish(quest: Quest) -> void:
	if not is_ready(quest):
		return
	if quest.reward != null and not _player.state.has_room(quest.reward):
		said.emit("Make room in your inventory for the reward.")
		return
	active.erase(quest.id)
	done[quest.id] = true
	if quest.goal == Quest.Goal.COLLECT:
		_player.state.remove_item(Items.find(quest.target), quest.count)
	if quest.reward != null:
		_player.state.add_item(quest.reward)
	_player.state.add_coins(quest.coins)
	said.emit("Quest complete: %s" % quest.title)
	_player.gain_experience(quest.experience)
	changed.emit()
	finished.emit(quest)


func _on_killed(data: EnemyData) -> void:
	for id in active:
		var quest := QuestBook.find(id)
		if (quest.goal == Quest.Goal.KILL and quest.target == data.id) or (quest.goal == Quest.Goal.SOLDIERS and data.faction != &""):
			_count(quest)


func _on_captured(region: RegionData) -> void:
	for id in active:
		var quest := QuestBook.find(id)
		if quest.goal == Quest.Goal.CAPTURE and quest.region == region:
			_count(quest)


func _count(quest: Quest) -> void:
	if active[quest.id] < quest.count:
		active[quest.id] += 1
		said.emit(quest.describe_goal(active[quest.id]))
		changed.emit()
