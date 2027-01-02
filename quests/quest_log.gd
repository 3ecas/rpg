class_name QuestLog
extends RefCounted
## The quests a player has taken and finished.

signal changed
signal said(text: String)
signal finished(quest: Quest)

const MAX_ACTIVE := 20
const ARMOR_SLOTS := [ItemData.GearSlot.OFFHAND, ItemData.GearSlot.HEAD, ItemData.GearSlot.CHEST, ItemData.GearSlot.LEGS,
		ItemData.GearSlot.FEET, ItemData.GearSlot.HANDS]

## Quest id -> kills so far.
var active: Dictionary[StringName, int] = {}
var done: Dictionary[StringName, bool] = {}
## The quest the arrow points to. Empty follows the story.
var tracked: StringName

var _player: Player


func _init(player: Player) -> void:
	_player = player
	player.killed.connect(_on_killed)
	player.captured.connect(_on_captured)
	player.state.changed.connect(changed.emit)
	player.arrived.connect(_on_arrived)
	changed.connect(_end_own, CONNECT_DEFERRED)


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


## The next step of the main story that is not finished, or null after the end.
func next_story() -> Quest:
	for quest in StoryWriter.path:
		if not done.has(quest.id):
			return quest
	return null


## What the arrow points to: the chosen quest, or the story, or any other.
func current() -> Quest:
	if active.has(tracked):
		return QuestBook.find(tracked)
	var story := next_story()
	if story != null:
		return story
	return QuestBook.find(active.keys()[0]) if not active.is_empty() else null


func track(quest: Quest) -> void:
	tracked = quest.id
	changed.emit()


## One line about what to do for a quest right now.
func describe(quest: Quest) -> String:
	if active.has(quest.id):
		if is_ready(quest) and quest.goal != Quest.Goal.TALK:
			var person := People.find(quest.receiver)
			return "Return to %s in %s" % [person.display_name, person.site.title] if person != null else "Done"
		return quest.describe_goal(progress(quest))
	if done.has(quest.id):
		return "Finished"
	if quest.level > _player.experience.level + 1:
		return "Reach level %d first. Help people, hunt and explore." % (quest.level - 1)
	var giver := People.find(quest.giver)
	return "Speak to %s in %s" % [giver.display_name, giver.site.title] if giver != null else ""


## Takes the story steps that need nobody to give them.
func start_own() -> void:
	var story := next_story()
	if story != null and story.giver == &"" and can_take(story):
		take(story)


func drop(quest: Quest) -> void:
	active.erase(quest.id)
	changed.emit()


func progress(quest: Quest) -> int:
	var state := _player.state
	match quest.goal:
		Quest.Goal.COLLECT, Quest.Goal.CARRY:
			return mini(state.bag_count(Items.find(quest.target)), quest.count)
		Quest.Goal.WEAR:
			var worn := 0
			for slot in ARMOR_SLOTS:
				var item: ItemData = state.gear.get(slot)
				if item != null and item.level >= quest.item_level:
					worn += 1
			return mini(worn, quest.count)
		Quest.Goal.WIELD:
			var weapon := state.weapon()
			return int(weapon != null and weapon.level >= quest.item_level and weapon.rarity >= quest.rarity)
		Quest.Goal.TOOL:
			var tool := state.best_tool(ItemData.Tool.AXE if quest.target == &"axe" else ItemData.Tool.PICKAXE)
			return int(tool != null and tool.level >= quest.item_level)
		Quest.Goal.COMPANION:
			return mini(_player.companions.all.size(), quest.count)
	return active.get(quest.id, 0)

func is_ready(quest: Quest) -> bool:
	return active.has(quest.id) and (quest.goal == Quest.Goal.TALK or progress(quest) >= quest.count)


func finish(quest: Quest) -> void:
	if not is_ready(quest):
		return
	if quest.reward != null and not _player.state.has_room(quest.reward, quest.reward_count):
		said.emit("Make room in your inventory for the reward.")
		return
	active.erase(quest.id)
	done[quest.id] = true
	if quest.goal == Quest.Goal.COLLECT:
		_player.state.remove_item(Items.find(quest.target), quest.count)
	if quest.reward != null:
		_player.state.add_item(quest.reward, quest.reward_count)
	_player.state.add_coins(quest.coins)
	said.emit("Quest complete: %s" % quest.title)
	_player.gain_experience(quest.experience)
	changed.emit()
	finished.emit(quest)
	start_own()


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


func _on_arrived(place: StringName) -> void:
	for id in active:
		var quest := QuestBook.find(id)
		if quest.goal == Quest.Goal.EXPLORE and quest.target == place:
			_count(quest)


## Hands in what has no one to hand it to.
func _end_own() -> void:
	for quest in quests():
		if quest.receiver == &"" and is_ready(quest):
			finish(quest)
			return
