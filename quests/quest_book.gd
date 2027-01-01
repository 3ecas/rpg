class_name QuestBook
## Writes the quests of every region: a story quest against the boss, hunts for
## each kind of mob, the tasks in data/quests/, and a letter to the next region.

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
	for region in Regions.all():
		_write_region(region)


static func _write_region(region: RegionData) -> void:
	var people := People.in_region(region)
	var elder: Person = people[0]
	var story := _add(region, "story", region.story_title, region.story_text, region.levels.y, elder)
	_hunt(story, region.boss, 1)
	story.is_story = true
	story.reward = Items.tiered(&"talisman_might", region.tier, Rarity.RARE)
	_set_rewards(story, 0.6, 12.0)
	# Islands stand outside the main story.
	var chain := Regions.mainland()
	var chapter := chain.find(region)
	if chapter > 0:
		story.after = [StringName("letter_%s" % chain[chapter - 1].id)]
		# Skipping ahead is fine too, but the story should be read in order.
		story.text += " They say you carry %d of the twelve shards already." % chapter

	var next := 1
	for i in region.mobs.size():
		var mob := region.mobs[i]
		var words := _hunts[(i + region.tier) % _hunts.size()]
		var name := _plural(mob.display_name)
		var level := mini(region.levels.x + roundi(i * 0.8), region.levels.y)
		var hunt := _add(region, "hunt_%s" % mob.id, words.write_title(name), words.write_text(name), level, people[next % people.size()])
		_hunt(hunt, mob, 12 if mob.group.y > 3 else 4 if mob.health > 1.5 else 7)
		if i % 2 == 0:
			hunt.reward = _gift(region, i)
		_set_rewards(hunt, words.experience, words.coins)
		next += 1
	for task in _tasks:
		if task.fits(region) and _write_task(region, task, people[next % people.size()]):
			next += 1
	if chapter >= 0 and chapter + 1 < chain.size():
		var beyond := chain[chapter + 1]
		var friend: Person = People.in_region(beyond)[0]
		var letter := _add(region, "letter", "The Road to %s" % beyond.display_name,
				"One shard is quiet, but the others are singing. Take this letter to %s in %s. They will know where to look next."
				% [friend.display_name, friend.site.title], region.levels.y, elder)
		letter.goal = Quest.Goal.TALK
		letter.target = friend.id
		letter.target_name = "%s in %s" % [friend.display_name, friend.site.title]
		letter.receiver = friend.id
		letter.after = [story.id]
		letter.is_story = true
		_set_rewards(letter, 0.25, 4.0)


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
	var quest := _add(region, String(task.id), task.write_title(name), task.write_text(name), level, giver)
	if item != null:
		quest.goal = Quest.Goal.COLLECT
		quest.target = item.id
		quest.target_name = name
		quest.count = task.count
	else:
		_hunt(quest, creatures[0], task.count)
	if task.reward != &"":
		quest.reward = Items.tiered(task.reward, region.tier)
	_set_rewards(quest, task.experience, task.coins)
	return true


## The first region is too far from the war for these.
static func _write_war_task(region: RegionData, task: QuestTemplate, giver: Person) -> bool:
	if region.tier == 0 or region.outposts == 0:
		return false
	var quest := _add(region, String(task.id), task.write_title(region.display_name), task.write_text(region.display_name),
			mini(region.levels.x + task.level_offset, region.levels.y), giver)
	quest.goal = task.goal
	quest.count = task.count
	if task.reward != &"":
		quest.reward = Items.tiered(task.reward, region.tier)
	_set_rewards(quest, task.experience, task.coins)
	return true


static func _add(region: RegionData, name: String, title: String, text: String, level: int, giver: Person) -> Quest:
	var quest := Quest.new()
	quest.id = StringName("%s_%s" % [name, region.id])
	quest.title = title
	quest.text = text
	quest.region = region
	quest.level = level
	quest.giver = giver.id
	quest.receiver = giver.id
	giver.quests.append(quest)
	_all[quest.id] = quest
	return quest


static func _hunt(quest: Quest, mob: EnemyData, count: int) -> void:
	quest.goal = Quest.Goal.KILL
	quest.target = mob.id
	quest.target_name = mob.display_name if mob.is_boss else _plural(mob.display_name)
	quest.count = count


## `share` is the part of a level it gives.
static func _set_rewards(quest: Quest, share: float, coins: float) -> void:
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
