class_name People
## Fills the settlements with people. The first one of a region is its elder,
## who tells the story.

const PER_SETTLEMENT := {Site.Kind.VILLAGE: 3, Site.Kind.TOWN: 4, Site.Kind.CITY: 6}
const ROLES: Array[String] = ["Guard", "Hunter", "Farmer", "Scholar", "Innkeeper", "Traveler", "Healer", "Miner", "Fisher", "Bard"]
const STARTS: Array[String] = ["Al", "Bren", "Cor", "Da", "El", "Fen", "Gar", "Hal", "Is", "Jor", "Ka", "Lor", "Mi", "Nor", "Or", "Per", "Quil", "Ros", "Sel", "Tam", "Ul", "Ves", "Wil", "Yr", "Zan"]
const ENDS: Array[String] = ["a", "an", "den", "dra", "el", "en", "gar", "ia", "ick", "in", "is", "la", "mir", "na", "o", "ra", "ric", "sa", "ven", "wyn"]
const SURNAMES: Array[String] = ["Ashdown", "Barrow", "Crane", "Dunmore", "Emberly", "Fairwind", "Greaves", "Holloway", "Ironwood", "Kestrel", "Lark", "Marsh", "Nightingale", "Oakes", "Pike", "Quarry", "Reed", "Stone", "Thatcher", "Vale", "Whitlock", "Yarrow"]

static var _all: Dictionary[StringName, Person] = {}


static func build(map: WorldMap) -> void:
	_all.clear()
	var random := RandomNumberGenerator.new()
	random.seed = WorldMap.SEED
	var used := {}
	for region in map.regions:
		var number := 0
		for site in map.sites:
			if site.region != region or not site.is_settlement():
				continue
			for i in PER_SETTLEMENT[site.kind]:
				var person := Person.new()
				person.id = StringName("%s_%d" % [region.id, number])
				person.role = "Elder" if number == 0 else ROLES[random.randi() % ROLES.size()]
				person.site = site
				person.color = Color.from_hsv(random.randf(), 0.35, 0.9)
				while person.display_name == "" or used.has(person.display_name):
					person.display_name = "%s%s %s" % [STARTS[random.randi() % STARTS.size()],
							ENDS[random.randi() % ENDS.size()], SURNAMES[random.randi() % SURNAMES.size()]]
				used[person.display_name] = true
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
