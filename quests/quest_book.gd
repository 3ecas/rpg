class_name QuestBook
## Writes the quests of every region: a story quest against the boss, hunts for
## each kind of mob, things to gather, a meal, and a letter to the next region.

const HUNTS: Array[Array] = [
	["Trouble with %s", "They come closer every night. Thin out the %s before someone gets hurt."],
	["%s on the Road", "No cart gets through any more. Make the road safe and clear out the %s."],
	["A Bounty: %s", "The notice says it all. Good coin for every one you bring down. The %s have earned it."],
	["Too Many %s", "One or two we could live with. Now there are %s behind every tree."],
	["For My Brother: %s", "He went out to check the traps and met the %s. Make them pay for it."],
	["The %s Problem", "I have tried bells, fire and shouting. Maybe you have better luck with the %s."],
	["Hunting %s", "You look like you can handle yourself. Prove it against the %s."],
]
const ERRANDS := {
	&"wood": ["Timber for the Roofs", "The last storm took half the roofs. Any %s you can spare will keep us dry.", 10],
	&"ore": ["Feed the Forge", "The forge is cold and the smith is grumpy. Bring some %s and fix both.", 8],
	&"herb": ["A Bitter Remedy", "There is fever in the house by the wall. I can treat it, if you find me %s.", 6],
	&"stone": ["Patching the Wall", "You could walk a cow through that gap. We need %s to close it.", 10],
	&"gem": ["Something That Shines", "My daughter marries in spring. I promised her a %s. I may have promised too much.", 2],
}

static var _all: Dictionary[StringName, Quest] = {}


static func all() -> Dictionary[StringName, Quest]:
	return _all


static func find(id: StringName) -> Quest:
	return _all.get(id)


## Needs the people first, because every quest belongs to one of them.
static func build() -> void:
	_all.clear()
	for region in Regions.all():
		_write_region(region)


static func _write_region(region: RegionData) -> void:
	var people := People.in_region(region)
	var elder: Person = people[0]
	var story := _add(region, "story", region.story[0], region.story[1], region.levels.y, elder)
	_hunt(story, region.boss, 1)
	story.is_story = true
	story.reward = Items.tiered(&"talisman_might", region.tier, Rarity.RARE)
	_set_rewards(story, 0.6, 12.0)
	if region.tier > 0:
		story.after = [StringName("letter_%d" % (region.tier - 1))]
		# Skipping ahead is fine too, but the story should be read in order.
		story.text += " They say you carry %d of the twelve shards already." % region.tier

	var next := 1
	for i in region.mobs.size():
		var mob := region.mobs[i]
		var lines: Array = HUNTS[(i + region.tier) % HUNTS.size()]
		var name := _plural(mob.display_name)
		var level := mini(region.levels.x + roundi(i * 0.8), region.levels.y)
		var hunt := _add(region, "hunt_%d" % i, lines[0] % name, lines[1] % name, level, people[next % people.size()])
		_hunt(hunt, mob, 12 if mob.group.y > 3 else 4 if mob.health > 1.5 else 7)
		if i % 2 == 0:
			hunt.reward = _gift(region, i)
		_set_rewards(hunt, 0.22, 2.0)
		next += 1
	for kind: StringName in ERRANDS:
		var row: Array = ERRANDS[kind]
		var item := Items.tiered(kind, region.tier)
		var errand := _add(region, String(kind), row[0], row[1] % item.display_name, region.levels.x, people[next % people.size()])
		errand.goal = Quest.Goal.COLLECT
		errand.target = item.id
		errand.target_name = item.display_name
		errand.count = row[2]
		_set_rewards(errand, 0.16, 2.5)
		next += 1
	var meal := Items.tiered(&"dish_feast", region.tier)
	var cooking := _add(region, "feast", "A Seat at the Table", "Nobody here has eaten properly in weeks. Cook us %s, and there is a place for you too."
			% meal.display_name, region.levels.x + 1, people[next % people.size()])
	cooking.goal = Quest.Goal.COLLECT
	cooking.target = meal.id
	cooking.target_name = meal.display_name
	cooking.count = 2
	cooking.reward = Items.tiered(&"elixir_might", region.tier)
	_set_rewards(cooking, 0.18, 2.0)

	if region.tier + 1 < Regions.all().size():
		var beyond: RegionData = Regions.all()[region.tier + 1]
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


static func _add(region: RegionData, name: String, title: String, text: String, level: int, giver: Person) -> Quest:
	var quest := Quest.new()
	quest.id = StringName("%s_%d" % [name, region.tier])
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
