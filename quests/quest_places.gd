class_name QuestPlaces
## Finds the place in the world where a quest goes on, for the maps and the arrow.

const NOWHERE := Vector2.INF
## For the circles of the followed quest and of all others.
const FOLLOWED_COLOR := Color(1.0, 0.78, 0.25)
const AREA_COLOR := Color(0.45, 0.8, 1.0)
## Areas with at least this share of the best one are worth a visit.
const PLENTY := 0.6


## In tiles, or NOWHERE.
static func of(quest: Quest, player: Player, map: WorldMap, war: War) -> Vector2:
	var quest_log := player.quests
	if not quest_log.active.has(quest.id):
		return _home_of(quest.giver) if quest_log.can_take(quest) else NOWHERE
	if quest_log.is_ready(quest):
		return _home_of(quest.receiver)
	var here := player.position / FlatTiles.SIZE
	if quest.goal == Quest.Goal.KILL and quest.target != quest.region.boss.id:
		var camps := PackedVector2Array()
		for camp: Camp in map.camps.of(quest.target):
			camps.append(camp.center)
		return _closest(here, camps, map.middle_of(quest.region))
	var circles := areas(quest, player, map, war)
	if circles.is_empty():
		return _home_of(quest.receiver)
	var middles := PackedVector2Array()
	for circle in circles:
		# What is gathered can be anywhere inside.
		if quest.goal == Quest.Goal.COLLECT and here.distance_to(Vector2(circle.x, circle.y)) < circle.z:
			return NOWHERE
		middles.append(Vector2(circle.x, circle.y))
	return _closest(here, middles, map.middle_of(quest.region))


## Circles around everywhere that a quest in the log can go on, as x, y and
## radius in tiles. Empty when it only needs a person, or is done.
static func areas(quest: Quest, player: Player, map: WorldMap, war: War) -> PackedVector3Array:
	var circles := PackedVector3Array()
	if not player.quests.active.has(quest.id) or player.quests.is_ready(quest):
		return circles
	match quest.goal:
		Quest.Goal.KILL:
			if quest.target != quest.region.boss.id:
				return map.camps.circles_of(quest.target)
			circles.append(_around(map.lair_of(quest.region)))
		Quest.Goal.EXPLORE:
			for site in map.sites:
				if site.title == String(quest.target):
					circles.append(_around(site))
			if circles.is_empty():
				for area in quest.region.areas:
					if area.title == String(quest.target):
						circles.append(_over(area, map))
		Quest.Goal.SOLDIERS, Quest.Goal.CAPTURE:
			for site: Site in war.holders:
				if site.region == quest.region and war.holders[site] != player.faction:
					circles.append(_around(site))
		Quest.Goal.COLLECT:
			circles = _sources(quest, map)
	return circles


## Where a material comes from: what grows or lies there, or who carries it.
static func _sources(quest: Quest, map: WorldMap) -> PackedVector3Array:
	var circles := PackedVector3Array()
	var region := quest.region
	for type in Harvests.types():
		if Harvests.of(region, type).drop.id != quest.target:
			continue
		var most := 0.0
		for area in region.areas:
			most = maxf(most, _plenty(area, type.where))
		for area in region.areas:
			if _plenty(area, type.where) >= most * PLENTY:
				circles.append(_over(area, map))
	for creature: EnemyData in region.mobs + region.animals:
		for kind in creature.loot:
			if Items.tiered(kind, region.tier).id == quest.target:
				circles.append_array(map.camps.circles_of(creature.id))
				break
	return circles


## How much of a kind of thing grows in an area, compared to others.
static func _plenty(area: AreaPlace, where: HarvestType.Where) -> float:
	match where:
		HarvestType.Where.FOREST: return area.trees
		HarvestType.Where.ROCKS: return area.rocks
	return maxf(1.0 - area.trees * 0.5 - area.rocks, 0.05)


static func _around(site: Site) -> Vector3:
	return Vector3(site.cell.x, site.cell.y, site.size() * 1.2)


static func _over(area: AreaPlace, map: WorldMap) -> Vector3:
	var heart := map.hearts[area.index]
	return Vector3(heart.x, heart.y, map.reaches[area.index])

static func _home_of(id: StringName) -> Vector2:
	var person := People.find(id)
	return Vector2(person.site.cell) if person != null else NOWHERE


static func _closest(here: Vector2, places: PackedVector2Array, otherwise: Vector2) -> Vector2:
	var best := otherwise
	var distance := INF
	for place in places:
		if here.distance_to(place) < distance:
			distance = here.distance_to(place)
			best = place
	return best
