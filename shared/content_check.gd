class_name ContentCheck
## Looks for mistakes in the files in data/, such as a name that is spelled
## wrong. Runs when a debug build starts, and writes what it finds as warnings
## in the Debugger panel, each with the file to look at.

static var _problems: Array[String] = []
static var _moves: PackedStringArray


static func report() -> void:
	for problem in find_problems():
		push_warning("data: " + problem)


static func find_problems() -> Array[String]:
	_problems = []
	_read_moves()
	_check_items()
	_check_legendaries()
	_check_regions()
	_check_factions()
	_check_quests()
	_check_ids(Spells.FOLDER)
	_check_ids(UiStyle.FOLDER)
	for ability in Spells.all():
		_check_look(ability)
		_need(ability.icon != null or VectorArt.has("abilities/%s" % ability.glyph), ability, "there is no picture art/abilities/%s.svg and no icon" % ability.glyph)
	_check_ids("res://data/stations")
	_check_codex()
	return _problems


static func _check_items() -> void:
	_check_ids(Items.FOLDER)
	for type in Items.types():
		_need(type.description != "", type, "the description is empty")
		_need(Models.has("items/%s" % type.shape), type, "there is no model models/items/%s.glb" % type.shape)
		if type is WeaponType:
			_need(type.move in _moves, type, "the hero has no movement \"%s\"" % type.move)
		for shop in type.sold_at:
			var station := StationTypes.find(shop)
			_need(station != null and station.is_shop, type, "there is no shop \"%s\"" % shop)
		if type.made_at != &"":
			_need(StationTypes.find(type.made_at) != null, type, "there is no station \"%s\"" % type.made_at)
			_need(not type.ingredients.is_empty(), type, "it can be made, but has no ingredients")
		for ingredient in type.ingredients:
			_need(Items.find_type(ingredient) != null, type, "there is no ingredient \"%s\"" % ingredient)
		if type is ArmorType:
			_need(type.weight != null, type, "the armor weight is empty")
		if type.material != &"":
			for region in Regions.all():
				_need(region.material_names.has(type.material) and region.material_colors.has(type.material), region,
						"a name or color is missing for the material \"%s\"" % type.material)


static func _check_legendaries() -> void:
	_check_ids(Legendaries.FOLDER)
	for each: Legendary in Legendaries.all().values():
		_need(Items.find(each.id) != null, each, "there is no \"%s\" in a region \"%s\"" % [each.type, each.region])
		_need(GearPower.all().has(each.power), each, "there is no power \"%s\"" % each.power)
		if each.source == Legendary.Source.CREATURE:
			_need(Creatures.find(each.creature) != null, each, "there is no creature \"%s\"" % each.creature)


static func _check_regions() -> void:
	var ids: Dictionary[StringName, Resource] = {}
	for region in Regions.all():
		_need(region.resource_path.get_base_dir().get_file() == String(region.id), region, "the id should be the name of the folder")
		_need(region.faction == &"" or Factions.find(region.faction) != null, region, "there is no faction \"%s\"" % region.faction)
		_need(not region.is_island or region.settlements.any(func(place: SettlementPlace) -> bool: return place.has_harbor), region, "an island needs a settlement with a harbor")
		for area in region.areas:
			_need(area.mob == &"" or area.mob_data() != null, region, "there is no mob \"%s\" for the area %s" % [area.mob, area.title])
		_need(region.levels.x <= region.levels.y, region, "the first level is above the last")
		_need(Models.has("nature/%s" % region.tree), region, "there is no model models/nature/%s.glb" % region.tree)
		_need(Mood.has(region.mood), region, "there is no mood \"%s\" in data/moods" % region.mood)
		for creature: EnemyData in region.mobs + region.animals + [region.boss]:
			_check_creature(creature)
		_need(not region.settlements.is_empty(), region, "there are no settlements")
		_need(not region.mobs.is_empty(), region, "the folder mobs is empty")
		_need(not region.animals.is_empty(), region, "the folder animals is empty")
		_need(Items.unique(region.tier) != null, region, "there is no legendary \"unique_%s\" for the boss" % region.id)
		_need(region.description != "", region, "the description is empty")
		for place: Resource in region.settlements + region.areas:
			_need(place.description != "", region, "%s has no description" % place.title)
		for creature: EnemyData in region.mobs + region.animals + [region.boss]:
			_need(not ids.has(creature.id), creature, "the id \"%s\" is used twice" % creature.id)
			ids[creature.id] = creature
			_need(creature.role != null, creature, "the role is empty")
			_need(creature.description != "", creature, "the description is empty")
			for material in creature.loot:
				_need(Items.find_type(material) != null, creature, "there is no item type \"%s\" to drop" % material)
			for attack in creature.attacks:
				_need(attack in BossAttacks.NAMES, creature, "there is no attack \"%s\"" % attack)
		_need(region.boss.role != null and region.boss.is_boss, region.boss, "the role of a boss should have Is Boss on")
		_need(not region.boss.attacks.is_empty(), region.boss, "a boss needs at least one attack")


static func _check_factions() -> void:
	for faction in Factions.all():
		_need(not faction.soldiers.is_empty(), faction, "the folder soldiers is empty")
		for soldier: EnemyData in faction.soldiers + [faction.commander]:
			_check_creature(soldier)
			_need(soldier.role != null, soldier, "the role is empty")
			for material in soldier.loot:
				_need(Items.find_type(material) != null, soldier, "there is no item type \"%s\" to drop" % material)


static func _check_quests() -> void:
	_check_ids("res://data/quests/tasks")
	for region in Regions.mainland():
		_check_chapter(region, StoryChapter.of(region.id))
	for task: QuestTemplate in Content.load_all("res://data/quests/tasks"):
		for id in task.regions:
			_need(Regions.find(id) != null, task, "there is no region \"%s\"" % id)
		_need(task.reward == &"" or Items.find_type(task.reward) != null, task, "there is no item type \"%s\" to give" % task.reward)
		var is_used := Regions.all().any(func(region: RegionData) -> bool:
			return QuestBook.find(StringName("%s_%s" % [task.id, region.id])) != null)
		_need(is_used, task, "nothing in its regions is called \"%s\"" % task.target)


static func _check_chapter(region: RegionData, chapter: StoryChapter) -> void:
	_need(chapter != null, region, "there is no chapter for it in data/story/chapters")
	if chapter == null:
		return
	for step in chapter.steps:
		var name := "the step \"%s\"" % step.id
		match step.goal:
			Quest.Goal.KILL:
				_need(Creatures.find(step.target) != null, chapter, "%s hunts \"%s\", which does not exist" % [name, step.target])
			Quest.Goal.COLLECT, Quest.Goal.CARRY:
				_need(Items.find_type(step.target) != null, chapter, "%s needs \"%s\", which does not exist" % [name, step.target])
			Quest.Goal.EXPLORE:
				_need((region.areas + region.settlements).any(func(place: Resource) -> bool: return place.title == String(step.target)),
						chapter, "%s goes to \"%s\", which is not in the region" % [name, step.target])
		_need(step.reward == &"" or Items.find_type(step.reward) != null or Legendaries.find(step.reward) != null, chapter,
				"%s gives \"%s\", which does not exist" % [name, step.reward])


static func _check_codex() -> void:
	_check_ids(CodexArticle.FOLDER)
	for article: CodexArticle in Content.load_all(CodexArticle.FOLDER):
		_need(article.text != "", article, "the text is empty")
		_need(article.known_after == &"" or QuestBook.find(article.known_after) != null, article, "there is no quest \"%s\"" % article.known_after)


## The movements of the hero.
static func _read_moves() -> void:
	var hero := Models.make(PersonFigure.MODEL)
	var player: AnimationPlayer = hero.find_children("*", "AnimationPlayer", true, false)[0]
	_moves = player.get_animation_list()
	hero.free()


static func _check_look(ability: AbilityData) -> void:
	_need(EffectTheme.has(ability.theme), ability, "there is no effect theme \"%s\"" % ability.theme)
	_need(ability.move in _moves, ability, "the hero has no movement \"%s\"" % ability.move)


static func _check_creature(creature: EnemyData) -> void:
	_need(Models.has("creatures/%s" % creature.look), creature, "there is no model models/creatures/%s.glb" % creature.look)
	_need(EffectTheme.has(creature.theme), creature, "there is no effect theme \"%s\"" % creature.theme)


static func _check_ids(folder: String) -> void:
	var ids: Dictionary[String, bool] = {}
	for resource in Content.load_all(folder):
		if &"id" in resource:
			# A single item and an item type may share an id, such as the first axe.
			var key := "%s %s" % [resource is ItemType, resource.id]
			_need(resource.id != &"", resource, "the id is empty")
			_need(not ids.has(key), resource, "the id \"%s\" is used twice" % resource.id)
			ids[key] = true


static func _need(is_fine: bool, resource: Resource, problem: String) -> void:
	var line := "%s: %s" % [resource.resource_path.trim_prefix("res://data/"), problem]
	if not is_fine and line not in _problems:
		_problems.append(line)
