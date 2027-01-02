class_name QuestBook
## Writes the quests of every region: hunts for each kind of mob and the tasks in
## data/quests/. The main story comes from story_writer.gd.

static var _all: Dictionary[StringName, Quest] = {}
static var _hunts: Array[QuestTemplate] = []
static var _tasks: Array[QuestTemplate] = []


static func all() -> Dictionary[StringName, Quest]:
	return _all


static func find(id: StringName) -> Quest:
	return _all.get(id)


## Needs the people first, because every quest belongs to one of them.
static func build() -> void:
	_all.clear()
	_hunts.assign(Content.load_all("res://data/quests/hunts"))
	_tasks.assign(Content.load_all("res://data/quests/tasks"))
	StoryWriter.write()
	for region in Regions.all():
		_write_region(region)


static func _write_region(region: RegionData) -> void:
	var people := People.in_region(region)
	var elder: Person = people[0]
	if region.is_island:
		# Islands stand outside the main story.
		var tale := add(region, "story", region.story_title, region.story_text, region.levels.y, elder)
		hunt(tale, region.boss, 1)
		tale.reward = Items.tiered(&"talisman_might", region.tier, Rarity.RARE)
		set_rewards(tale, 0.6, 12.0)

	var next := 1
	for i in region.mobs.size():
		var mob := region.mobs[i]
		var words := _hunts[(i + region.tier) % _hunts.size()]
		var name := _plural(mob.display_name)
		var level := mini(region.levels.x + roundi(i * 0.8), region.levels.y)
		var task := add(region, "hunt_%s" % mob.id, words.write_title(name), words.write_text(name), level, people[next % people.size()])
		hunt(task, mob, 12 if mob.group.y > 3 else 4 if mob.health > 1.5 else 7)
		if i % 2 == 0:
			task.reward = _gift(region, i)
		set_rewards(task, words.experience, words.coins)
		next += 1
	for template in _tasks:
		if template.fits(region) and _write_task(region, template, people[next % people.size()]):
			next += 1


## Returns false when the region does not have what the task asks for.
static func _write_task(region: RegionData, task: QuestTemplate, giver: Person) -> bool:
	if task.goal == Quest.Goal.SOLDIERS or task.goal == Quest.Goal.CAPTURE:
		return _write_war_task(region, task, giver)
	var item := Items.tiered(task.target, region.tier) if task.goal == Quest.Goal.COLLECT else null
	var creatures := (region.mobs + region.animals).filter(func(each: EnemyData) -> bool: return each.id == task.target)
	if item == null and creatures.is_empty():
		return false
	var name: String = item.display_name if item != null else _plural(creatures[0].display_name)
	var level := mini(region.levels.x + task.level_offset, region.levels.y)
	var quest := add(region, String(task.id), task.write_title(name), task.write_text(name), level, giver)
	if item != null:
		quest.goal = Quest.Goal.COLLECT
		quest.target = item.id
		quest.target_name = name
		quest.count = task.count
	else:
		hunt(quest, creatures[0], task.count)
	if task.reward != &"":
		quest.reward = Items.tiered(task.reward, region.tier)
	set_rewards(quest, task.experience, task.coins)
	return true


## The first region is too far from the war for these.
static func _write_war_task(region: RegionData, task: QuestTemplate, giver: Person) -> bool:
	if region.tier == 0 or region.outposts == 0:
		return false
	var quest := add(region, String(task.id), task.write_title(region.display_name), task.write_text(region.display_name),
			mini(region.levels.x + task.level_offset, region.levels.y), giver)
	quest.goal = task.goal
	quest.count = task.count
	if task.reward != &"":
		quest.reward = Items.tiered(task.reward, region.tier)
	set_rewards(quest, task.experience, task.coins)
	return true


static func add(region: RegionData, name: String, title: String, text: String, level: int, giver: Person) -> Quest:
	var quest := Quest.new()
	quest.id = StringName("%s_%s" % [name, region.id])
	quest.title = title
	quest.text = text
	quest.region = region
	quest.level = level
	if giver != null:
		quest.giver = giver.id
		quest.receiver = giver.id
		giver.quests.append(quest)
	_all[quest.id] = quest
	return quest


static func hunt(quest: Quest, mob: EnemyData, count: int) -> void:
	quest.goal = Quest.Goal.KILL
	quest.target = mob.id
	quest.target_name = mob.display_name if mob.is_boss else _plural(mob.display_name)
	quest.count = count


## `share` is the part of a level it gives.
static func set_rewards(quest: Quest, share: float, coins: float) -> void:
	quest.experience = roundi(Scaling.experience_needed(quest.level) * share)
	quest.coins = roundi(Scaling.price(quest.level) * coins)


static func _gift(region: RegionData, number: int) -> ItemData:
	var types := Items.gear_types()
	return Items.tiered(types[(number * 7 + region.tier * 5) % types.size()], region.tier, Rarity.UNCOMMON)


static func _plural(name: String) -> String:
	if name.ends_with("Wolf"):
		return name.left(-1) + "ves"
	if name.ends_with("Witch") or name.ends_with("Leech"):
		return name + "es"
	if name.ends_with("Mummy"):
		return name.left(-1) + "ies"
	return name if name.ends_with("Dead") else name + "s"
