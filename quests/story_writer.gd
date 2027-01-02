class_name StoryWriter
## Turns the chapters in data/story/ into quests that follow each other.

## Every step of the main story in order, from the cave to the crater.
static var path: Array[Quest] = []


static func write() -> void:
	path.clear()
	var chain := Regions.mainland()
	var awakening: StoryChapter = load(StoryChapter.AWAKENING)
	var first: Person = People.in_region(chain[0])[0]
	for step in awakening.steps:
		var quest := _write_step(chain[0], step, null)
		if step.goal == Quest.Goal.TALK:
			_send_to(quest, first)
	for i in chain.size():
		_write_chapter(chain[i], i, chain[i + 1] if i + 1 < chain.size() else null)


static func last() -> Quest:
	return path.back()


static func _write_chapter(region: RegionData, number: int, beyond: RegionData) -> void:
	var teller: Person = People.in_region(region)[0]
	var chapter := StoryChapter.of(region.id)
	if chapter != null:
		for step in chapter.steps:
			_write_step(region, step, teller)
	var boss := _add(region, "story", region.story_title, region.story_text, region.levels.y, teller)
	QuestBook.hunt(boss, region.boss, 1)
	boss.reward = Items.tiered(&"talisman_might", region.tier, Rarity.RARE)
	QuestBook.set_rewards(boss, 0.6, 12.0)
	if number > 0:
		boss.text += " You carry %d of the twelve shards already." % number
	if beyond == null:
		return
	var friend: Person = People.in_region(beyond)[0]
	var words := chapter.farewell if chapter != null else "Take this letter to {friend} in {town}."
	var letter := _add(region, "letter", "The Road to %s" % beyond.display_name.replace("The ", "the "),
			words.replace("{friend}", friend.display_name).replace("{town}", friend.site.title), region.levels.y, teller)
	_send_to(letter, friend)
	QuestBook.set_rewards(letter, 0.25, 4.0)


static func _write_step(region: RegionData, step: StoryStep, teller: Person) -> Quest:
	var quest := _add(region, "step_%s" % step.id, step.title, step.text, mini(region.levels.x + step.level_offset, region.levels.y), teller)
	quest.text_light = step.text_light
	quest.text_dark = step.text_dark
	quest.goal = step.goal
	quest.target = step.target
	quest.target_name = String(step.target)
	quest.count = step.count
	quest.goal_text = step.goal_text
	quest.item_level = step.item_level if step.item_level > 0 else region.gear_level()
	quest.rarity = step.rarity
	match step.goal:
		Quest.Goal.KILL:
			QuestBook.hunt(quest, Creatures.find(step.target), step.count)
		Quest.Goal.COLLECT, Quest.Goal.CARRY:
			var item := Items.tiered(step.target, region.tier)
			quest.target = item.id
			quest.target_name = item.display_name
		Quest.Goal.TOOL:
			quest.target_name = "an axe" if step.target == &"axe" else "a pickaxe"
			quest.level = maxi(quest.level, quest.item_level)
		Quest.Goal.WEAR, Quest.Goal.WIELD:
			# Nobody is asked for gear that they can not use yet.
			quest.level = maxi(quest.level, quest.item_level)
	if step.reward != &"":
		quest.reward = Items.find(step.reward)
		if quest.reward == null or Legendaries.find(step.reward) == null:
			quest.reward = Items.tiered(step.reward, region.tier, step.reward_rarity)
		quest.reward_count = step.reward_count
	QuestBook.set_rewards(quest, step.experience, step.coins)
	return quest


static func _send_to(quest: Quest, person: Person) -> void:
	quest.goal = Quest.Goal.TALK
	quest.target = person.id
	quest.target_name = "%s in %s" % [person.display_name, person.site.title]
	quest.receiver = person.id


static func _add(region: RegionData, name: String, title: String, text: String, level: int, giver: Person) -> Quest:
	var quest := QuestBook.add(region, name, title, text, level, giver)
	quest.is_story = true
	if not path.is_empty():
		quest.after = [last().id]
	path.append(quest)
	return quest
