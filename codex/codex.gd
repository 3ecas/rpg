class_name Codex
## Collects everything in the game for the encyclopedia. New files in data/
## show up here on their own.

enum Section { GUIDE, STATS, LORE, REGIONS, SETTLEMENTS, AREAS, PEOPLE, CREATURES, BOSSES, SOLDIERS, WEAPONS, ARMOR, JEWELRY, CONSUMABLES, MATERIALS,
		LEGENDARIES, ABILITIES, WORKPLACES, FACTIONS }

const NAMES: Dictionary[Section, String] = {
	Section.GUIDE: "How to play",
	Section.STATS: "Stats and their icons",
	Section.LORE: "Lore",
	Section.REGIONS: "Regions",
	Section.SETTLEMENTS: "Cities and villages",
	Section.AREAS: "Areas",
	Section.PEOPLE: "People",
	Section.CREATURES: "Creatures",
	Section.BOSSES: "Bosses",
	Section.SOLDIERS: "Soldiers",
	Section.WEAPONS: "Weapons and tools",
	Section.ARMOR: "Armor",
	Section.JEWELRY: "Rings and talismans",
	Section.CONSUMABLES: "Food and potions",
	Section.MATERIALS: "Materials",
	Section.LEGENDARIES: "Legendary items",
	Section.ABILITIES: "Abilities",
	Section.WORKPLACES: "Shops and workplaces",
	Section.FACTIONS: "Light and Darkness",
}
const CAVE_NAME := "The Sealed Cave"

static var _all: Dictionary[String, CodexEntry] = {}


## Everything, in the order of the sections. Needs the people of the world.
static func all() -> Array[CodexEntry]:
	if _all.is_empty():
		_build()
	return _all.values()


static func find(key: String) -> CodexEntry:
	all()
	return _all.get(key)


## Forgets everything, for when a new world has new people.
static func clear() -> void:
	_all.clear()


## The key of the page about an item or ability. Rarer versions share the page
## of the common one.
static func key_of(thing: Usable) -> String:
	if thing is AbilityData:
		return "ability:%s" % thing.id
	var item := thing as ItemData
	if Legendaries.find(item.id) == null and item.type != &"":
		return "item:%s_%s" % [item.type, item.region]
	return "item:%s" % item.id


static func _build() -> void:
	var articles := Content.load_all(CodexArticle.FOLDER)
	articles.sort_custom(func(a: CodexArticle, b: CodexArticle) -> bool: return a.order < b.order)
	for article: CodexArticle in articles:
		_add("article:%s" % article.id, article.title, Section.LORE if article.section == CodexArticle.Section.LORE else Section.GUIDE, article)
	for stat in StatTypes.all():
		_add("stat:%s" % stat.id, stat.title, Section.STATS, stat)
	for region in Regions.all():
		_add("region:%s" % region.id, region.display_name, Section.REGIONS, region, region, region.grass.lightened(0.45)).group = ""
		for place in region.settlements:
			_add("place:%s" % place.title, place.title, Section.SETTLEMENTS, place, region)
		for area in region.areas:
			_add("area:%s:%s" % [region.id, area.title], area.title, Section.AREAS, area, region)
		for person in People.in_region(region):
			_add("person:%s" % person.id, person.display_name, Section.PEOPLE, person, region, person.color)
	_add_creatures()
	_add_items()
	for ability in Spells.all():
		_add("ability:%s" % ability.id, ability.display_name, Section.ABILITIES, ability, null, ability.color.lightened(0.3))
	for station in StationTypes.all():
		_add("station:%s" % station.id, station.title, Section.WORKPLACES, station, null, station.color.lightened(0.3))
	for faction in Factions.all():
		_add("faction:%s" % faction.id, faction.display_name, Section.FACTIONS, faction, null, faction.color)


static func _add_creatures() -> void:
	for data: EnemyData in Creatures.all().values():
		var home := Creatures.home_of(data.id)
		var section := Section.SOLDIERS if data.faction != &"" else Section.BOSSES if data.is_boss else Section.CREATURES
		var entry := _add("creature:%s" % data.id, data.display_name, section, data, home, data.color.lightened(0.25))
		if data.faction != &"":
			entry.group = Factions.find(data.faction).army
		elif home == null:
			entry.group = CAVE_NAME


static func _add_items() -> void:
	for item in Items.basics():
		var section := Section.MATERIALS
		if Legendaries.find(item.id) != null:
			section = Section.LEGENDARIES
		elif item.gear_slot == ItemData.GearSlot.RING or item.gear_slot == ItemData.GearSlot.TALISMAN:
			section = Section.JEWELRY
		elif item.kind == ItemData.Kind.WEAPON or item.tool != ItemData.Tool.NONE:
			section = Section.WEAPONS
		elif item.kind == ItemData.Kind.ARMOR:
			section = Section.ARMOR
		elif item.kind == ItemData.Kind.CONSUMABLE:
			section = Section.CONSUMABLES
		var entry := _add("item:%s" % item.id, item.display_name, section, item, Regions.find(item.region), item.color.lightened(0.35))
		if entry.group == "":
			entry.group = "Everywhere"


static func _add(key: String, title: String, section: Section, thing: Object, region: RegionData = null, color := Color(0.9, 0.9, 0.93)) -> CodexEntry:
	var entry := CodexEntry.new()
	entry.key = key
	entry.title = title
	entry.section = section
	entry.thing = thing
	# Dark things still need a name that can be read.
	entry.color = color.lerp(Color.WHITE, clampf(0.72 - color.get_luminance(), 0.0, 0.5))
	if region != null:
		entry.region = region.id
		entry.group = region.display_name
	_all[key] = entry
	return entry
