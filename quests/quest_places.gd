class_name QuestPlaces
## Finds the place in the world where a quest goes on, for the map and the arrow.

const NOWHERE := Vector2.INF


## In tiles, or NOWHERE.
static func of(quest: Quest, player: Player, map: WorldMap, war: War) -> Vector2:
	var quest_log := player.quests
	if not quest_log.active.has(quest.id):
		return _home_of(quest.giver) if quest_log.can_take(quest) else NOWHERE
	if quest_log.is_ready(quest):
		return _home_of(quest.receiver)
	var here := player.position / FlatTiles.SIZE
	match quest.goal:
		Quest.Goal.KILL:
			if quest.target == quest.region.boss.id:
				return Vector2(map.lair_of(quest.region).cell)
			return _closest(here, _areas(quest.region, map, func(area: AreaPlace) -> bool: return area.mob == quest.target), map.middle_of(quest.region))
		Quest.Goal.EXPLORE:
			for site in map.sites:
				if site.title == String(quest.target):
					return Vector2(site.cell)
			return _closest(here, _areas(quest.region, map, func(area: AreaPlace) -> bool: return area.title == String(quest.target)), NOWHERE)
		Quest.Goal.SOLDIERS, Quest.Goal.CAPTURE:
			var posts := PackedVector2Array()
			for site: Site in war.holders:
				if site.region == quest.region and war.holders[site] != player.faction:
					posts.append(site.cell)
			return _closest(here, posts, map.middle_of(quest.region))
		Quest.Goal.COLLECT:
			# It can be anywhere, as long as it is the right region.
			return NOWHERE if map.region_at(Vector2i(here)) == quest.region else map.middle_of(quest.region)
	return _home_of(quest.receiver)


static func _home_of(id: StringName) -> Vector2:
	var person := People.find(id)
	return Vector2(person.site.cell) if person != null else NOWHERE


static func _areas(region: RegionData, map: WorldMap, fits: Callable) -> PackedVector2Array:
	var found := PackedVector2Array()
	for area in region.areas:
		if fits.call(area):
			found.append(map.hearts[area.index])
	return found


static func _closest(here: Vector2, places: PackedVector2Array, otherwise: Vector2) -> Vector2:
	var best := otherwise
	var distance := INF
	for place in places:
		if here.distance_to(place) < distance:
			distance = here.distance_to(place)
			best = place
	return best
