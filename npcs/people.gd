class_name People
## Fills the settlements with people. The first one of a region is its elder,
## who tells the story.

const NAMES: NameList = preload("res://data/people.tres")

static var _all: Dictionary[StringName, Person] = {}


static func build(map: WorldMap) -> void:
	_all.clear()
	Codex.clear()
	var random := RandomNumberGenerator.new()
	random.seed = WorldMap.SHAPE.world_seed
	var used := {}
	for region in map.regions:
		var number := 0
		for site in map.sites:
			if site.region != region or not site.is_settlement():
				continue
			for i in NAMES.count_in(site.kind):
				var person := Person.new()
				person.id = StringName("%s_%d" % [region.id, number])
				person.role = "Elder" if number == 0 else NAMES.roles[random.randi() % NAMES.roles.size()]
				person.site = site
				person.color = Color.from_hsv(random.randf(), 0.35, 0.9)
				while person.display_name == "" or used.has(person.display_name):
					person.display_name = "%s%s %s" % [NAMES.starts[random.randi() % NAMES.starts.size()],
							NAMES.ends[random.randi() % NAMES.ends.size()], NAMES.surnames[random.randi() % NAMES.surnames.size()]]
				used[person.display_name] = true
				var quirk := NAMES.quirks[absi(hash(person.id)) % NAMES.quirks.size()]
				person.description = "%s %s" % [NAMES.role_texts.get(person.role, ""), quirk]
				var chapter := StoryChapter.of(region.id) if number == 0 else null
				if chapter != null:
					person.display_name = chapter.teller
					person.description = chapter.teller_text
				_all[person.id] = person
				number += 1


static func find(id: StringName) -> Person:
	return _all.get(id)


static func count() -> int:
	return _all.size()


static func in_region(region: RegionData) -> Array[Person]:
	var people: Array[Person] = []
	for person: Person in _all.values():
		if person.site.region == region:
			people.append(person)
	return people


static func in_site(site: Site) -> Array[Person]:
	var people: Array[Person] = []
	for person: Person in _all.values():
		if person.site == site:
			people.append(person)
	return people


## What a person has for the player: 2 something to hand in, 1 a new quest, 0 nothing.
static func has_for(person: Person, quest_log: QuestLog) -> int:
	for quest in quest_log.quests():
		if quest.receiver == person.id and quest_log.is_ready(quest):
			return 2
	for quest in person.quests:
		if quest_log.can_take(quest):
			return 1
	return 0
