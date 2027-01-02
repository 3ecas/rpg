class_name CodexPage
extends VBoxContainer
## The right side of the encyclopedia: everything about one entry.

signal link_pressed(key: String)

const WIDTH := 450.0
const TEMPERS: Array[String] = ["Attacks on sight", "Peaceful until it is hurt", "Runs away"]
const SIZES: Array[String] = ["Village", "Town", "City"]

var _player: Player
var _world: World


func setup(player: Player, world: World) -> void:
	_player = player
	_world = world
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)


func show_entry(entry: CodexEntry) -> void:
	PanelStyle.clear(self)
	var thing := entry.thing
	if thing is Usable:
		_show_usable(thing)
	elif thing is EnemyData:
		_show_creature(entry, thing)
	elif thing is RegionData:
		_show_region(thing)
	elif thing is SettlementPlace:
		_show_settlement(entry, thing)
	elif thing is AreaPlace:
		_show_area(thing)
	elif thing is Person:
		_show_person(thing)
	elif thing is StationType:
		_show_station(thing)
	elif thing is Faction:
		_show_faction(thing)
	elif thing is CodexArticle:
		_show_article(thing)
	elif thing is StatData:
		_show_stat(thing)


func _show_article(article: CodexArticle) -> void:
	_add_title(article.title)
	if article.known_after != &"" and not _player.quests.done.has(article.known_after):
		_add("You do not know this yet. Follow the story.", PanelStyle.DIM_COLOR)
	else:
		_add(article.text)


func _show_stat(stat: StatData) -> void:
	_add_header(stat.title, "Stat", func(canvas: Control) -> void:
		canvas.draw_texture_rect(stat.picture(), Rect2(Vector2.ZERO, canvas.size).grow(-14.0), false))
	_add(stat.text)


func _show_usable(thing: Usable) -> void:
	add_child(ItemCard.create(thing, _player))
	if thing is not ItemData:
		return
	var item := thing as ItemData
	var region := Regions.find(item.region)
	if region == null:
		return
	var legendary := Legendaries.find(item.id)
	if legendary != null:
		if legendary.source == Legendary.Source.BOSS:
			_add_links("Carried by", ["creature:%s" % region.boss.id])
		elif legendary.source == Legendary.Source.CREATURE:
			_add_links("Carried by", ["creature:%s" % legendary.creature])
		_add_links("Region", ["region:%s" % region.id])
		return
	_add_links("Dropped by", ItemSources.droppers(item).map(func(data: EnemyData) -> String: return "creature:%s" % data.id))
	var type := Items.find_type(item.type)
	if type.made_at != &"":
		_add_links("Made at", ["station:%s" % type.made_at])
		_add_links("Made of", type.ingredients.keys().map(func(part: StringName) -> String: return "item:%s_%s" % [part, region.id]))
	var uses := Items.types().filter(func(each: ItemType) -> bool: return each.ingredients.has(item.type))
	_add_links("Used to make", uses.map(func(each: ItemType) -> String: return "item:%s_%s" % [each.id, region.id]))
	_add_links("Sold at", type.sold_at.map(func(shop: StringName) -> String: return "station:%s" % shop))
	_add_links("Region", ["region:%s" % region.id])


func _show_creature(entry: CodexEntry, data: EnemyData) -> void:
	var home := Regions.find(entry.region)
	var level := home.levels if home != null else Vector2i.ONE
	var where := "Level %d to %d" % [level.x, level.y]
	if data.faction != &"":
		where = "As strong as the region it fights in"
		level = Vector2i.ONE * _player.experience.level
	elif data.is_boss:
		level.x = level.y
		where = "Boss, level %d" % level.y
	elif home == null:
		where = "Level 1"
	_add_header(data.display_name, where, func(canvas: Control) -> void:
		canvas.draw_texture_rect(Photos.creature(data), Rect2(Vector2.ZERO, canvas.size), false))
	_add(data.description)
	var kills: int = _player.records.kills.get(data.id, 0)
	_add("You have defeated %d." % kills if kills > 0 else "You have not defeated one yet.", PanelStyle.GOOD_COLOR if kills > 0 else PanelStyle.DIM_COLOR)
	_add_heading("In a fight")
	_add(TEMPERS[data.temper] + ". " + (data.role.description if data.role != null else ""))
	var health := "%d" % roundi(Scaling.mob_health(level.x) * data.health)
	var damage := "%d" % roundi(Scaling.mob_damage(level.x) * data.damage)
	if level.x != level.y:
		health += " to %d" % roundi(Scaling.mob_health(level.y) * data.health)
		damage += " to %d" % roundi(Scaling.mob_damage(level.y) * data.damage)
	_add("Health %s%s" % [health, ", damage %s before armor" % damage if data.damage > 0.0 else ", harmless"])
	for attack in data.attacks:
		_add(CodexWords.get_words().attacks.get(attack, String(attack)), PanelStyle.BAD_COLOR)
	if home != null:
		_add_links("Carries", data.loot.map(func(kind: StringName) -> String: return "item:%s_%s" % [kind, home.id]))
		var treasures := Legendaries.carried_by(data.id).map(func(each: Legendary) -> String: return "item:%s" % each.id)
		if data.is_boss:
			treasures.append("item:%s" % Items.unique(home.tier).id)
		_add_links("Legendary", treasures)
		_add_links("Seen most in", home.areas.filter(func(area: AreaPlace) -> bool: return data in area.residents).map(_area_key))
		_add_links("Region", ["region:%s" % home.id])
	if data.faction != &"":
		_add_links("Fights for", ["faction:%s" % data.faction])


func _show_region(region: RegionData) -> void:
	_add_title(region.display_name)
	var side := Factions.find(region.faction)
	_add("Level %d to %d, %s%s" % [region.levels.x, region.levels.y, "land of " + side.display_name if side != null else "both sides fight over it",
			", an island" if region.is_island else ""], PanelStyle.DIM_COLOR)
	_add(region.description)
	_add_links("Cities and villages", region.settlements.map(func(place: SettlementPlace) -> String: return "place:%s" % place.title))
	_add_links("Areas", region.areas.map(_area_key))
	_add_links("Boss", ["creature:%s" % region.boss.id])
	_add_links("Creatures", (region.mobs + region.animals).map(func(data: EnemyData) -> String: return "creature:%s" % data.id))
	_add_links("Materials", Items.material_types().map(func(id: StringName) -> String: return "item:%s_%s" % [id, region.id]))


func _show_settlement(entry: CodexEntry, place: SettlementPlace) -> void:
	var region := Regions.find(entry.region)
	_add_title(place.title)
	_add("%s in %s%s" % [SIZES[place.size], region.display_name, ", with a harbor" if place.has_harbor else ""], PanelStyle.DIM_COLOR)
	_add(place.description)
	for site in _world.map.sites:
		if site.is_settlement() and site.title == place.title:
			_add("You have been here." if _world.discovered.has(site.cell) else "You have not been here yet.", PanelStyle.DIM_COLOR)
			_add_links("People", People.in_site(site).map(func(person: Person) -> String: return "person:%s" % person.id))
			var stations: Array[String] = []
			for station in StationTypes.in_settlement(site.kind):
				if "station:%s" % station.id not in stations:
					stations.append("station:%s" % station.id)
			_add_links("Shops and workplaces", stations)
	_add_links("Region", ["region:%s" % region.id])


func _show_area(area: AreaPlace) -> void:
	var region := area.region
	_add_title(area.title)
	_add("%s in %s" % [CodexWords.get_words().lands[area.land], region.display_name], PanelStyle.DIM_COLOR)
	_add(area.description)
	_add_links("Home to", area.residents.map(func(mob: EnemyData) -> String: return "creature:%s" % mob.id))
	_add_links("Region", ["region:%s" % region.id])


func _show_person(person: Person) -> void:
	_add_header(person.display_name, person.role, func(canvas: Control) -> void:
		canvas.draw_texture_rect(Photos.person(PersonLook.of_person(person)), Rect2(Vector2.ZERO, canvas.size), false))
	_add(person.description)
	var tasks := person.quests.filter(func(quest: Quest) -> bool: return not quest.is_story)
	if not tasks.is_empty():
		_add_heading("Has work for you")
		for quest: Quest in tasks:
			var is_done := _player.quests.done.has(quest.id)
			_add("%s, level %d%s" % [quest.title, quest.level, ", finished" if is_done else ""], PanelStyle.GOOD_COLOR if is_done else PanelStyle.TEXT_COLOR)
	_add_links("Lives in", ["place:%s" % person.site.title])


func _show_station(station: StationType) -> void:
	_add_title(station.title)
	_add("Shop" if station.is_shop else "Workplace", PanelStyle.DIM_COLOR)
	_add(station.description)
	# The goods differ in every region, so the links show those of where you are.
	var here := _world.region if _world.region != null else Regions.all()[0]
	var goods := Items.types().filter(func(type: ItemType) -> bool:
		return station.id in type.sold_at if station.is_shop else type.made_at == station.id)
	_add_links("%s in %s" % ["Sells" if station.is_shop else "Makes", here.display_name],
			goods.map(func(type: ItemType) -> String: return "item:%s_%s" % [type.id, here.id]))


func _show_faction(faction: Faction) -> void:
	_add_title(faction.display_name, faction.color)
	_add("%s. %s" % [faction.army, faction.motto], PanelStyle.DIM_COLOR)
	_add(faction.text)
	if _player.faction == faction.id:
		_add("This is your side.", PanelStyle.GOOD_COLOR)
	_add_links("Homeland", Regions.all().filter(func(region: RegionData) -> bool: return region.faction == faction.id).map(
			func(region: RegionData) -> String: return "region:%s" % region.id))
	_add_links("Army", (faction.soldiers + [faction.commander]).map(func(data: EnemyData) -> String: return "creature:%s" % data.id))


func _area_key(area: AreaPlace) -> String:
	return "area:%s:%s" % [area.region.id, area.title]


func _add_title(title: String, color := PanelStyle.TITLE_COLOR) -> void:
	_add_text(title, 21, color)


func _add_heading(title: String) -> void:
	_add_text(title, 14, PanelStyle.TITLE_COLOR)


func _add(message: String, color := PanelStyle.TEXT_COLOR) -> void:
	_add_text(message, 15, color)


func _add_text(message: String, font_size: int, color: Color) -> void:
	var label := PanelStyle.text(message, font_size, color)
	label.custom_minimum_size.x = WIDTH - 20.0
	add_child(label)


func _add_header(title: String, subtitle: String, paint: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	var picture := Control.new()
	picture.custom_minimum_size = Vector2(88, 88)
	picture.draw.connect(paint.bind(picture))
	row.add_child(picture)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(PanelStyle.text(title, 21, PanelStyle.TITLE_COLOR))
	column.add_child(PanelStyle.text(subtitle, 14, PanelStyle.DIM_COLOR))
	row.add_child(column)


## A heading with buttons to other pages. Keys without a page are left out.
func _add_links(title: String, keys: Array) -> void:
	var found := keys.map(func(key: String) -> CodexEntry: return Codex.find(key)).filter(func(entry: CodexEntry) -> bool: return entry != null)
	if found.is_empty():
		return
	_add_heading(title)
	var flow := HFlowContainer.new()
	flow.custom_minimum_size.x = WIDTH - 20.0
	flow.add_theme_constant_override("h_separation", 5)
	flow.add_theme_constant_override("v_separation", 5)
	add_child(flow)
	for entry: CodexEntry in found:
		var link := PanelStyle.button(entry.title, link_pressed.emit.bind(entry.key))
		link.custom_minimum_size.y = 26
		link.add_theme_font_size_override("font_size", 13)
		link.add_theme_color_override("font_color", entry.color)
		flow.add_child(link)
